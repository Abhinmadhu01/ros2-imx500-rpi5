## Summary

<!-- Describe what this PR changes and why. -->

## Related Issue

<!-- Fixes #(issue) -->

## Type of Change

- [ ] Bug fix
- [ ] New feature or enhancement
- [ ] Documentation update
- [ ] CI / build / repository hygiene

## Verification Checklist

- [ ] Shell scripts pass `shellcheck run.sh entrypoint.sh scripts/doctor.sh`
- [ ] `Dockerfile` passes `hadolint`
- [ ] Python syntax check passes (`python3 -m py_compile scripts/*.py examples/*.py`)
- [ ] Markdown link check passes (`python3 scripts/check_md_links.py`)
- [ ] If third-party packages or models changed, `THIRD_PARTY_NOTICES.md` is updated
- [ ] Tested on Raspberry Pi 5 + IMX500 hardware (or noted why not tested)
