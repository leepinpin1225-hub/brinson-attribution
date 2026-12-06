"""Brinson-Hood-Beebower and Brinson-Fachler attribution by sector."""
def bhb(rows):
    """rows: list of (sector, wp, wb, rp, rb). Returns per-sector effects and totals."""
    out = []
    for s, wp, wb, rp, rb in rows:
        out.append(dict(sector=s, allocation=(wp - wb) * rb, selection=wb * (rp - rb), interaction=(wp - wb) * (rp - rb)))
    return out
def brinson_fachler(rows):
    rb_total = sum(wb * rb for _, _, wb, _, rb in rows)
    return [dict(sector=s, allocation=(wp - wb) * (rb - rb_total), selection=wb * (rp - rb), interaction=(wp - wb) * (rp - rb))
            for s, wp, wb, rp, rb in rows]
def active_return(rows):
    return sum(wp * rp for _, wp, _, rp, _ in rows) - sum(wb * rb for _, _, wb, _, rb in rows)
