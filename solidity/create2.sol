// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Create2Factory{
    event Deploy(address indexed deployedAddr,bytes32 salt);

    function computeAddress(bytes32 salt,bytes memory bytecode)public view returns (address){
        bytes32 hash = keccak256(abi.encodePacked(
            bytes1(0xff),
            address(this),
            salt,
            keccak256(bytecode)
        ));
        return address(uint160(uint256(hash)));
    }

    function deploy(bytes32 salt,bytes memory bytecode)external returns(address deployed){
        assembly{
            deployed := create2(0,add(bytecode,0x20),mload(bytecode),salt)
        }
        require(deployed != address(0), "deploy failed: duplicate salt + bytecode");
        emit Deploy(deployed, salt);
    }
}

contract DemoTarget{
    uint256 public x;
    function setX(uint256 v)external {
        x = v;
    }
        
    function getX()external view returns(uint256){
        return x;
    }
}