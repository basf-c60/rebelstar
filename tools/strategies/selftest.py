"""Check that the driver can select a unit and read the panel."""
from drive import Driver


def run(log):
    d = Driver()
    log('turn', d.m[30645], 'side', d.m[35933])
    for u in (200, 201, 229, 240):
        log(u, d.find(u), d.unit_summary(u))
    d.select(201)
    log('current unit', d.m[35806])
    log(d.panel())
    d.screen('work/obs/selftest.png')
