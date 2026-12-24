// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract MultiSigWallet is ReentrancyGuard{
    event SubmitTransaction(uint256 indexed txId,address to,uint256 value,bytes data);
    event ConfirmTransaction(uint256 indexed txId,address indexed owner);
    event ExecuteTransaction(uint256 indexed txId);

    struct Transaction{
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 confirmCount;
    }

    address[] public owners;
    mapping(address=>bool)public isOwner;
    uint256 public threshold;
    Transaction[] public txs;
    mapping(uint256 => mapping(address => bool)) public confirmed;

    modifier onlyOwner(){
        require(isOwner[msg.sender],"not owner");
        _;
    }

    constructor(address[] memory _owners,uint256 _threshold){
        require(_owners.length>0,"no owners");
        require(_threshold > 0 && _threshold <= _owners.length,"invalid threshold");

        for (uint i = 0;i< _owners.length;i++){
            address o = _owners[i];
            require(o != address(0),"zero address");
            require(!isOwner[o],"duplicate owner");
            isOwner[o] = true;
            owners.push(o);
        }
        threshold = _threshold;
    }

    function submit(address to,uint256 value,bytes calldata data) external onlyOwner{
        txs.push(Transaction({
            to:to,
            value:value,
            data:data,
            executed:false,
            confirmCount:0
        }));
        emit SubmitTransaction(txs.length- 1, to, value, data);
    }

    function confirm(uint256 txId) external onlyOwner{
        require(txId < txs.length,"tx not exist");
        Transaction storage t = txs[txId];
        require(!t.executed,"executed");
        require(!confirmed[txId][msg.sender],"already");

        confirmed[txId][msg.sender] = true;
        t.confirmCount += 1;
        emit ConfirmTransaction(txId, msg.sender);
    }

    function execute(uint256 txId) external nonReentrant{
        require(txId < txs.length,"tx not exist");
        Transaction storage t = txs[txId];
        require(!t.executed,"executed");
        require(t.confirmCount >= threshold,"not enough confirm");

        t.executed = true;
        (bool success,) = t.to.call{value:t.value,gas:50000}(t.data);
        require(success,"call failed");
        emit ExecuteTransaction(txId);
    }

    receive() external payable { }
}