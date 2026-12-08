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

- [ ] Shell scripts pass `shellcheck camera/entrypoint.sh camera/scripts/start-publisher.sh imx500-firmware/install-firmware.sh`
- [ ] Every `*/Dockerfile` passes `hadolint`
- [ ] Python syntax check passes (`python3 -m py_compile scripts/*.py camera/scripts/*.py camera/examples/*.py`)
- [ ] Markdown link check passes (`python3 scripts/check_md_links.py`)
- [ ] If third-party packages or models changed, `THIRD_PARTY_NOTICES.md` is updated
- [ ] Tested on Raspberry Pi 5 + IMX500 hardware running balenaOS (or noted why not tested)
