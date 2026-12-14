# shellcheck shell=bash
# SPDX-License-Identifier: GPL-2.0-only
# Pure checks: tests can exercise these predicates without privileges or hardware.

supported_release() {
    [[ $1 =~ ^7\.[0-9]+\.[0-9]+-[0-9]+\.fc45\.x86_64$ ]]
}

# Accept stock logs or our explicit quirk marker, not an unrecognized 1/1 pair.
# Limit calibration checks to the same real SPI devices as the binding lines.
check_amp_log() {
    local logs=$1 dev prefix vs left right
    prefix='spi0-CSC3551:00-cs35l41-hda.'
    left='SSID: 10431A63, BST: 1, VSPK: 1, CH: L, FW EN: 1, SPKID: 1'
    vs=0
    if grep -Fq "${prefix}1: UX3405CA: experimental right VSPK switch enabled" <<<"$logs"; then
        vs=1
    fi
    right="SSID: 10431A63, BST: 1, VSPK: $vs, CH: R, FW EN: 1, SPKID: 1"
    if ! grep -Fxq "cs35l41-hda ${prefix}0: CS35L41 Bound - $left" <<<"$logs"; then
        echo 'Left amplifier configuration did not match.' >&2
        return 1
    fi
    if ! grep -Fxq "cs35l41-hda ${prefix}1: CS35L41 Bound - $right" <<<"$logs"; then
        echo 'Right amplifier did not match. Check for a native fix first.' >&2
        return 1
    fi
    for dev in 0 1; do
        if ! grep -Fq "${prefix}${dev}: Calibration applied:" <<<"$logs"; then
            echo "Missing calibration for amp $dev. Check with ASUS." >&2
            return 1
        fi
    done
}
