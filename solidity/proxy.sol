// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Proxy{
    address public logic;
    address public admin;

    event Upgrade(address oldLogic,address newLogic);

    constructor(address _logic){
        logic = _logic;
        admin = msg.sender;
    }

     modifier onlyAdmin() {
        require(msg.sender == admin,"not admin");
        _;
    }

    function upgrade(address newLogic) external onlyAdmin{
        require(newLogic != address(0),"zero address");
        emit Upgrade(logic, newLogic);
        logic = newLogic;
    }    

    fallback() external payable{
        address impl = logic;
        assembly{
            calldatacopy(0,0,calldatasize())
            let result := delegatecall(gas(),impl,0,calldatasize(),0,0)
            returndatacopy(0,0,returndatasize())
            switch result
            case 0 {revert(0,returndatasize())}
            default {return (0,returndatasize())}
        }
    }


    receive() external payable { }
}

contract LogicV1{
    address public logic;
    address public admin;
    uint256 public value;

    function setValue(uint256 v) external {
        value = v;
    }
    function getValue() external view returns(uint256){
        return value;
    }
}