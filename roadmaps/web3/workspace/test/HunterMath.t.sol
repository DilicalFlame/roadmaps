// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {HunterMath} from "hunter/HunterMath.sol";

contract HunterMathTest is Test {
    function test_MulWadDown() public pure {
        assertEq(HunterMath.mulWadDown(2e18, 3e18), 6e18);
        assertEq(HunterMath.mulWadDown(1, 1), 0);
    }

    function testFuzz_DivUndoesMul(uint128 x) public pure {
        assertEq(HunterMath.divWadDown(HunterMath.mulWadDown(x, 1e18), 1e18), x);
    }
}
