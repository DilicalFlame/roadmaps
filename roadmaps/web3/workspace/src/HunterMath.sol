// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title HunterMath
/// @notice The first piece of your hunter library. Grow it with the rule of two:
///         the second time a quest needs a helper, it moves here with a test.
library HunterMath {
    uint256 internal constant WAD = 1e18;

    error DivisionByZero();

    /// @notice Multiplies two WAD numbers, rounding down.
    function mulWadDown(uint256 x, uint256 y) internal pure returns (uint256) {
        return (x * y) / WAD;
    }

    /// @notice Divides two WAD numbers, rounding down.
    function divWadDown(uint256 x, uint256 y) internal pure returns (uint256) {
        if (y == 0) revert DivisionByZero();
        return (x * WAD) / y;
    }
}
