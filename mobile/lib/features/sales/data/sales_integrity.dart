/// Consistency rules of the sales ledger (v6, extended in v7), as one SQL query that
/// returns the first offending row ID (sale, sale line or refund), or no
/// row when everything holds. Used by tests, the repository's
/// [SalesRepository.reconcile] and backup validation (on the staged copy).
///
/// - A sale's revenue by kind and its deposit equal the sum of its lines.
/// - Each sale has exactly one `sale` payment, of the sale total and method.
/// - A reversed sale has exactly one reversal payment of minus the total.
/// - Each deposit line's liability (sum of its events) equals the bottles
///   charged minus refunds still in effect (0 once the sale is reversed),
///   never negative, at the line's original rate.
/// - A refund uses its line's original rate and belongs to that line's sale.
/// - (v7) A sale is reversed or returned, never both. A returned sale has
///   one `sale_return` payment of minus its total in its method (none for a
///   ₱0 sale), matching amounts, and exactly one return line per original
///   stock movement of that sale.
/// - (v7) Each opening-deposit cohort has one opening event of its count,
///   never owes below zero, and every event uses the cohort rate; an undo
///   reverses a refund of the same cohort and size.
/// - (v8) A credit sale's `sale` payment is its actual initial payment
///   (`total − credit`, none when method is `credit`); its reversal/return
///   pays back only that, and the breakdown `paid + repayments refunded +
///   debt cancelled = total` matches the refund rows and the cancel event.
///   A credit sale has one obligation; once cancelled it owes nothing.
/// - (v8) Each customer's cached balance = Σ debt events = Σ obligation
///   outstanding (never negative; archived customers owe nothing). Every
///   obligation stays within 0…amount and matches its origin event; every
///   reduction is fully allocated to the same customer's obligations; undo
///   rows mirror the originals; repayment refunds never exceed the
///   repayment, keep its method, and an undo refunds it whole.
const salesInconsistencySql = '''
SELECT s.id FROM sales s WHERE
  s.merchandise_centavos <> COALESCE((SELECT SUM(l.amount_centavos) FROM sale_lines l
    WHERE l.sale_id = s.id AND l.kind = 'merchandise'), 0)
  OR s.service_centavos <> COALESCE((SELECT SUM(l.amount_centavos) FROM sale_lines l
    WHERE l.sale_id = s.id AND l.kind = 'service'), 0)
  OR s.charge_centavos <> COALESCE((SELECT SUM(l.amount_centavos) FROM sale_lines l
    WHERE l.sale_id = s.id AND l.kind = 'charge'), 0)
  OR s.deposit_centavos <> COALESCE((SELECT SUM(l.deposit_centavos) FROM sale_lines l
    WHERE l.sale_id = s.id), 0)
  OR s.line_count <> (SELECT COUNT(*) FROM sale_lines l
    WHERE l.sale_id = s.id AND l.role = 'item')
  OR (SELECT COUNT(*) FROM sale_payments p WHERE p.sale_id = s.id
    AND p.kind = 'sale') <> CASE WHEN s.payment_method = 'credit' THEN 0
    ELSE 1 END
  OR EXISTS (SELECT 1 FROM sale_payments p WHERE p.sale_id = s.id
    AND p.kind = 'sale' AND (p.net_centavos <> s.total_centavos
    - s.credit_centavos OR p.method <> s.payment_method))
  OR (EXISTS (SELECT 1 FROM sale_reversals r WHERE r.sale_id = s.id)
    AND ((SELECT COUNT(*) FROM sale_payments p WHERE p.sale_id = s.id
      AND p.kind = 'sale_reversal') <> CASE WHEN s.payment_method = 'credit'
      THEN 0 ELSE 1 END
    OR EXISTS (SELECT 1 FROM sale_payments p WHERE p.sale_id = s.id
      AND p.kind = 'sale_reversal' AND (p.net_centavos <> s.credit_centavos
      - s.total_centavos OR p.method <> s.payment_method))))
  OR (EXISTS (SELECT 1 FROM sale_reversals r WHERE r.sale_id = s.id)
    AND EXISTS (SELECT 1 FROM sale_returns t WHERE t.sale_id = s.id))
  OR (SELECT COUNT(*) FROM sale_payments p WHERE p.sale_id = s.id
    AND p.kind = 'sale_return') <> CASE WHEN EXISTS (SELECT 1 FROM
    sale_returns t WHERE t.sale_id = s.id) AND s.total_centavos
    - s.credit_centavos > 0 THEN 1 ELSE 0 END
  OR EXISTS (SELECT 1 FROM sale_payments p JOIN sale_returns t
    ON t.id = p.return_id WHERE p.sale_id = s.id AND (t.sale_id <> s.id
    OR p.net_centavos <> s.credit_centavos - s.total_centavos
    OR p.method <> s.payment_method))
  OR (s.credit_centavos > 0 AND NOT EXISTS (SELECT 1 FROM
    customer_debt_obligations o WHERE o.sale_id = s.id))
  OR (s.credit_centavos > 0 AND (EXISTS (SELECT 1 FROM sale_reversals r
    WHERE r.sale_id = s.id) OR EXISTS (SELECT 1 FROM sale_returns t
    WHERE t.sale_id = s.id)) AND (SELECT o.amount_centavos
    - COALESCE((SELECT SUM(a.amount_centavos) FROM customer_debt_allocations a
    WHERE a.obligation_id = o.id), 0) FROM customer_debt_obligations o
    WHERE o.sale_id = s.id) <> 0)
  OR EXISTS (SELECT 1 FROM sale_reversals r WHERE r.sale_id = s.id AND (
    r.paid_refund_centavos <> s.total_centavos - s.credit_centavos
    OR r.paid_refund_centavos + r.repayment_refund_centavos
      + r.credit_cancelled_centavos <> r.total_centavos
    OR r.repayment_refund_centavos <> COALESCE((SELECT SUM(f.amount_centavos)
      FROM customer_repayment_refunds f WHERE f.reversal_id = r.id), 0)
    OR r.credit_cancelled_centavos <> -COALESCE((SELECT SUM(e.amount_centavos)
      FROM customer_debt_events e WHERE e.reversal_id = r.id), 0)))
  OR EXISTS (SELECT 1 FROM sale_returns t WHERE t.sale_id = s.id AND (
    t.paid_refund_centavos <> s.total_centavos - s.credit_centavos
    OR t.paid_refund_centavos + t.repayment_refund_centavos
      + t.credit_cancelled_centavos <> t.total_centavos
    OR t.repayment_refund_centavos <> COALESCE((SELECT SUM(f.amount_centavos)
      FROM customer_repayment_refunds f WHERE f.return_id = t.id), 0)
    OR t.credit_cancelled_centavos <> -COALESCE((SELECT SUM(e.amount_centavos)
      FROM customer_debt_events e WHERE e.return_id = t.id), 0)))
  OR EXISTS (SELECT 1 FROM sale_returns t WHERE t.sale_id = s.id AND (
    t.store_id <> s.store_id OR t.total_centavos <> s.total_centavos
    OR t.merchandise_centavos <> s.merchandise_centavos
    OR t.service_centavos <> s.service_centavos
    OR t.charge_centavos <> s.charge_centavos
    OR t.deposit_centavos <> s.deposit_centavos
    OR t.payment_method <> s.payment_method
    OR (SELECT COUNT(*) FROM sale_return_lines rl WHERE rl.return_id = t.id)
      <> (SELECT COUNT(*) FROM inventory_movements m
        WHERE m.document_id = s.inventory_document_id)
    OR EXISTS (SELECT 1 FROM sale_return_lines rl JOIN inventory_movements m
      ON m.id = rl.movement_id WHERE rl.return_id = t.id AND (
        m.document_id IS NOT s.inventory_document_id
        OR m.store_id <> t.store_id OR rl.item_id <> m.item_id
        OR rl.quantity <> ABS(m.quantity_delta)))))
UNION ALL
SELECT l.id FROM sale_lines l JOIN sales s ON s.id = l.sale_id
WHERE l.containers_charged > 0 AND (
  COALESCE((SELECT SUM(e.containers) FROM deposit_events e
    WHERE e.sale_line_id = l.id), 0) <>
  CASE WHEN EXISTS (SELECT 1 FROM sale_reversals r WHERE r.sale_id = s.id)
    OR EXISTS (SELECT 1 FROM sale_returns t WHERE t.sale_id = s.id)
    THEN 0
    ELSE l.containers_charged - COALESCE((SELECT SUM(d.containers)
      FROM deposit_refunds d WHERE d.sale_line_id = l.id AND NOT EXISTS
      (SELECT 1 FROM sale_reversals r WHERE r.refund_id = d.id)), 0)
  END
  OR COALESCE((SELECT SUM(e.amount_centavos) FROM deposit_events e
    WHERE e.sale_line_id = l.id), 0) <>
    COALESCE((SELECT SUM(e.containers) FROM deposit_events e
    WHERE e.sale_line_id = l.id), 0) * l.deposit_rate_centavos
  OR COALESCE((SELECT SUM(e.containers) FROM deposit_events e
    WHERE e.sale_line_id = l.id), 0) < 0)
UNION ALL
SELECT l.id FROM sale_lines l
WHERE l.containers_charged = 0 AND EXISTS (SELECT 1 FROM deposit_events e
  WHERE e.sale_line_id = l.id)
UNION ALL
SELECT d.id FROM deposit_refunds d JOIN sale_lines l ON l.id = d.sale_line_id
WHERE d.rate_centavos <> l.deposit_rate_centavos OR d.sale_id <> l.sale_id
UNION ALL
SELECT c.id FROM deposit_opening_cohorts c JOIN deposit_opening_batches b
  ON b.id = c.batch_id
WHERE c.store_id <> b.store_id
  OR COALESCE((SELECT SUM(e.containers) FROM deposit_opening_events e
    WHERE e.cohort_id = c.id), 0) < 0
  OR (SELECT COUNT(*) FROM deposit_opening_events e WHERE e.cohort_id = c.id
    AND e.kind = 'opening' AND e.containers = c.opening_containers) <> 1
  OR (SELECT COUNT(*) FROM deposit_opening_events e WHERE e.cohort_id = c.id
    AND e.kind = 'opening') <> 1
UNION ALL
SELECT e.id FROM deposit_opening_events e JOIN deposit_opening_cohorts c
  ON c.id = e.cohort_id
WHERE e.rate_centavos <> c.rate_centavos OR e.store_id <> c.store_id
  OR (e.kind = 'refund_undo' AND NOT EXISTS (SELECT 1
    FROM deposit_opening_events r WHERE r.id = e.reverses_event_id
    AND r.kind = 'refund' AND r.cohort_id = e.cohort_id
    AND r.containers = -e.containers))
UNION ALL
SELECT r.id FROM sale_reversals r WHERE r.refund_id IS NOT NULL AND (
  r.paid_refund_centavos <> r.total_centavos
  OR r.repayment_refund_centavos <> 0 OR r.credit_cancelled_centavos <> 0)
UNION ALL
SELECT c.id FROM customers c WHERE
  c.balance_centavos <> COALESCE((SELECT SUM(e.amount_centavos)
    FROM customer_debt_events e WHERE e.customer_id = c.id), 0)
  OR c.balance_centavos <> COALESCE((SELECT SUM(o.amount_centavos)
    FROM customer_debt_obligations o WHERE o.customer_id = c.id), 0)
    - COALESCE((SELECT SUM(a.amount_centavos) FROM customer_debt_allocations a
    WHERE a.customer_id = c.id), 0)
  OR (c.archived_at_utc IS NOT NULL AND c.balance_centavos <> 0)
UNION ALL
SELECT o.id FROM customer_debt_obligations o
  JOIN customer_debt_events e ON e.id = o.event_id
WHERE e.customer_id <> o.customer_id OR e.store_id <> o.store_id
  OR e.amount_centavos <> o.amount_centavos
  OR e.kind <> CASE o.kind WHEN 'sale' THEN 'sale_credit'
    WHEN 'opening' THEN 'opening' ELSE 'correction_up' END
  OR COALESCE((SELECT SUM(a.amount_centavos) FROM customer_debt_allocations a
    WHERE a.obligation_id = o.id), 0) NOT BETWEEN 0 AND o.amount_centavos
  OR EXISTS (SELECT 1 FROM customer_debt_allocations a
    WHERE a.obligation_id = o.id AND a.customer_id <> o.customer_id)
  OR (o.kind = 'sale' AND NOT EXISTS (SELECT 1 FROM sales s
    WHERE s.id = o.sale_id AND s.customer_id = o.customer_id
    AND s.credit_centavos = o.amount_centavos AND e.sale_id = s.id))
UNION ALL
SELECT e.id FROM customer_debt_events e WHERE
  (e.kind IN ('sale_credit', 'opening', 'correction_up') AND NOT EXISTS
    (SELECT 1 FROM customer_debt_obligations o WHERE o.event_id = e.id))
  OR (e.kind NOT IN ('sale_credit', 'opening', 'correction_up')
    AND COALESCE((SELECT SUM(a.amount_centavos) FROM customer_debt_allocations a
    WHERE a.event_id = e.id), 0) <> -e.amount_centavos)
  OR EXISTS (SELECT 1 FROM customer_debt_allocations a WHERE a.event_id = e.id
    AND (a.customer_id <> e.customer_id OR a.store_id <> e.store_id))
  OR (e.kind IN ('repayment_undo', 'correction_undo') AND NOT EXISTS
    (SELECT 1 FROM customer_debt_events r WHERE r.id = e.reverses_event_id
    AND r.customer_id = e.customer_id AND r.amount_centavos = -e.amount_centavos
    AND r.kind = CASE e.kind WHEN 'repayment_undo' THEN 'repayment'
    ELSE 'correction_down' END))
  OR ((e.kind = 'repayment') <> EXISTS (SELECT 1 FROM customer_repayments p
    WHERE p.event_id = e.id AND p.customer_id = e.customer_id
    AND p.amount_centavos = -e.amount_centavos))
  OR (e.kind = 'sale_cancel' AND NOT EXISTS (SELECT 1
    FROM customer_debt_obligations o WHERE o.sale_id = e.sale_id
    AND o.customer_id = e.customer_id))
UNION ALL
SELECT a.id FROM customer_debt_allocations a
WHERE a.reverses_allocation_id IS NOT NULL AND NOT EXISTS (SELECT 1
  FROM customer_debt_allocations b JOIN customer_debt_events u
  ON u.id = a.event_id WHERE b.id = a.reverses_allocation_id
  AND b.obligation_id = a.obligation_id
  AND b.amount_centavos = -a.amount_centavos
  AND b.event_id = u.reverses_event_id)
UNION ALL
SELECT p.id FROM customer_repayments p WHERE
  COALESCE((SELECT SUM(f.amount_centavos) FROM customer_repayment_refunds f
    WHERE f.repayment_id = p.id), 0) > p.amount_centavos
  OR EXISTS (SELECT 1 FROM customer_repayment_refunds f
    WHERE f.repayment_id = p.id AND (f.method <> p.method
    OR f.store_id <> p.store_id))
  OR EXISTS (SELECT 1 FROM customer_repayment_refunds f
    WHERE f.repayment_id = p.id AND f.kind = 'undo'
    AND (f.amount_centavos <> p.amount_centavos OR NOT EXISTS (SELECT 1
    FROM customer_debt_events u WHERE u.id = f.event_id
    AND u.kind = 'repayment_undo' AND u.reverses_event_id = p.event_id)))
  OR (EXISTS (SELECT 1 FROM customer_debt_events u
    WHERE u.reverses_event_id = p.event_id)
    <> EXISTS (SELECT 1 FROM customer_repayment_refunds f
    WHERE f.repayment_id = p.id AND f.kind = 'undo'))
LIMIT 1
''';
