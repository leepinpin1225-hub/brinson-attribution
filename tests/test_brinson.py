import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / 'src'))
from brinson import bhb, brinson_fachler, active_return

def test_wikipedia_example():
    # Worked example on Wikipedia "Performance attribution": weights 90% vs 70%, returns 5% vs 3%
    e = bhb([('Equities', .90, .70, .05, .03)])[0]
    assert abs(e['allocation'] - .006) < 1e-12
    assert abs(e['selection'] - .014) < 1e-12
    assert abs(e['interaction'] - .004) < 1e-12

def test_effects_sum_to_active_return():
    rows = [('Banks', .30, .20, .040, .030), ('Energy', .10, .20, -.020, .010),
            ('Healthcare', .25, .25, .050, .030), ('Tech', .35, .35, .010, .020)]   # teaching data
    for model in (bhb, brinson_fachler):
        tot = sum(x['allocation'] + x['selection'] + x['interaction'] for x in model(rows))
        assert abs(tot - active_return(rows)) < 1e-12
