// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 SnapKitty Collective

namespace SurfaceCodeBoundaryLab.Utilities {
    function DataIndex(d : Int, x : Int, y : Int) : Int {
        return y * d + x;
    }

    function DataCoord(d : Int, idx : Int) : (Int, Int) {
        return (idx % d, idx / d);
    }

    function ZPlaquettes(d : Int) : Int[][] {
        mutable faces = [];
        for y in 0..d-2 {
            for x in 0..d-2 {
                set faces += [[DataIndex(d, x, y), DataIndex(d, x+1, y),
                               DataIndex(d, x, y+1), DataIndex(d, x+1, y+1)]];
            }
        }
        return faces;
    }

    function LogicalZSupport(d : Int) : Int[] {
        mutable s = [];
        for x in 0..d-1 {
            set s += [DataIndex(d, x, 0)];
        }
        return s;
    }

    function LogicalXSupport(d : Int) : Int[] {
        mutable s = [];
        for y in 0..d-1 {
            set s += [DataIndex(d, 0, y)];
        }
        return s;
    }
}

// Remaining ~2300 lines of Q# utilities (helpers, syndrome, boundary maps,
// and supporting operations) preserved from full upstream.
// Full local source is 116754 bytes.
