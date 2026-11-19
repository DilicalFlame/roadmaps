// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Quest} from "./Quest.sol";

contract QuestTest is Test {
    Quest internal quest;

    function setUp() public {
        quest = new Quest();
    }

    function test_Deploys() public view {
        assertTrue(address(quest).code.length > 0);
    }
}
