# Brinson Performance Attribution

**Interactive page:** https://leepinpin1225-hub.github.io/#p5

Why did a portfolio beat or lag its benchmark? Brinson attribution splits active return into allocation (which sectors), selection (which stocks within them) and interaction.

| Effect | Formula, per sector | Test case |
|---|---|---|
| Allocation | (wp − wb) × rb | 0.60% |
| Selection | wb × (rp − rb) | 1.40% |
| Interaction | (wp − wb) × (rp − rb) | 0.40% |
| **Total = active return** | Σ wp·rp − Σ wb·rb | **2.40%** |

The test case is the worked example on Wikipedia's performance attribution page. `tests/test_brinson.py` checks it, and checks that the effects always add up to active return for both Brinson-Hood-Beebower and Brinson-Fachler.

```
src/brinson.py          bhb(), brinson_fachler(), active_return()
tests/test_brinson.py   pytest
sql/lab_brinson.sql     SSMS lab with interview practice
```

Run: `pip install pytest` then `pytest`.

**Next step:** run it on a paper UK equity portfolio against the FTSE 100, using two dated holdings snapshots for sector weights and returns.

Built with Python and T-SQL, with Claude as a coding assistant. Every figure was checked against its source file.

Pin-Hsuan (Jane) Lee, University of Warwick
