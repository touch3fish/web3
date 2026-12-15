// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract SafeToken is ERC20,ERC20Pausable,Ownable{
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initSupply
    ) ERC20(name_,symbol_) Ownable(msg.sender){
        _mint(msg.sender,initSupply*10**decimals());
    }

    function pause() public onlyOwner{
        _pause();
    }

    function unpause() public onlyOwner{
        _unpause();
    }

    function batchTransfer(address[] calldata recepients,uint256[] calldata amounts)external {
        require(recepients.length == amounts.length,"array length not equal");
        for (uint i = 0;i <recepients.length;i++){
            transfer(recepients[i],amounts[i]);
        }
    }

    function _update(address from,address to,uint256 value) internal override (ERC20,ERC20Pausable){
        super._update(from,to,value);
    }
}