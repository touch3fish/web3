// SPDX-License-Identifier: MIT
pragma solidity ^0.9.0;

import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";

contract StringDemo{
    using Strings for uint256;
    using Strings for address;

    function numToString(uint256 n) external pure returns(string memory){
        return n.toString();
    }
    function addrHex(address a) external pure returns(string memory){
        return a.toHexString();
    }
}
