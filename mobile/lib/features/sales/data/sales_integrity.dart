/// Consistency rules of the sales ledger (v6), as one SQL query that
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
    AND p.kind = 'sale') <> 1
  OR NOT EXISTS (SELECT 1 FROM sale_payments p WHERE p.sale_id = s.id
    AND p.kind = 'sale' AND p.net_centavos = s.total_centavos
    AND p.method = s.payment_method)
  OR (EXISTS (SELECT 1 FROM sale_reversals r WHERE r.sale_id = s.id)
    AND (SELECT COUNT(*) FROM sale_payments p WHERE p.sale_id = s.id
      AND p.kind = 'sale_reversal' AND p.net_centavos = -s.total_centavos) <> 1)
UNION ALL
SELECT l.id FROM sale_lines l JOIN sales s ON s.id = l.sale_id
WHERE l.containers_charged > 0 AND (
  COALESCE((SELECT SUM(e.containers) FROM deposit_events e
    WHERE e.sale_line_id = l.id), 0) <>
  CASE WHEN EXISTS (SELECT 1 FROM sale_reversals r WHERE r.sale_id = s.id)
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
LIMIT 1
''';
