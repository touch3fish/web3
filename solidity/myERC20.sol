// SPDX-License-Identifier: MIT
pragma solidity ^0.8.7;

interface IERC20 {
    event Transfer(address indexed from,address indexed to,uint256 value);
    event Approval(address indexed owner,address indexed spender,uint256 value);
    function totalSupply() external view returns(uint256);
    function balanceOf(address acount) external view returns(uint256);
    function transfer(address to,uint256 amount) external returns(bool);
    function allowance(address owner,address spender) external view returns(uint256);
    function approve(address spender, uint256 amount) external returns(bool);
    function transferFrom(address spender,address to, uint256 amount) external returns(bool);
}

contract MyERC20 is IERC20{
    string public name;
    string public symbol;
    uint8 public decimals;
    uint256 public totalSupply;

    mapping (address => uint256) private _balances;
    mapping (address=>mapping (address => uint256))private _allowances;

    address public owner;
    bool public paused;

    error notOwner();
    error isPaused();

    constructor(string memory _name,string memory _symbol,uint8 _decaimals,uint256 initSupply){
        name = _name;
        symbol = _symbol;
        decimals = _decaimals;
        owner = msg.sender;
        uint256 supply = initSupply * (10**uint256(_decaimals));
        _balances[msg.sender] = supply;
        totalSupply = supply;
        emit Transfer(address(0), msg.sender, supply);
    }

    modifier onlyOwner(){
        if (msg.sender != owner) revert notOwner();
        _;
    }
     
    modifier whenNotPaused(){
        if (paused) revert isPaused();
        _;
    } 

    function pause() external onlyOwner{
        paused = true;
    }

    function unpause() external onlyOwner{
        paused = false;
    }

    function balanceOf(address account) external view returns(uint256){
        return _balances[account];
    }

    function transfer(address to,uint256 amount) external whenNotPaused returns(bool){
        address sender = msg.sender;
        require(_balances[sender]>=amount,"balance insufficient");
        _balances[sender] -= amount;
        _balances[to] += amount;
        emit Transfer(sender, to, amount);
        return true;
    }
 
    function approve(address spender,uint256 amount) external returns(bool){
        _allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function allowance(address _owner,address spender) external view returns(uint256){
        return _allowances[_owner][spender];
    }

    function transferFrom(address from,address to,uint256 amount) external whenNotPaused returns(bool){
        address spender = msg.sender;
        require(_allowances[from][spender] >= amount,"allowance insufficient");
        require(_balances[from] >= amount, "balance insufficient");
        _allowances[from][spender] -= amount;
        _balances[from] -= amount;
        _balances[to] += amount;
        emit Transfer(from, to, amount);
        return true;
    }

    function batchTransfer(address[] calldata recipients,uint256[] calldata amounts)external whenNotPaused{
        require(recipients.length == amounts.length,"length mismatch");
        address sender = msg.sender;
        uint256 total;
        for (uint i = 0;i<recipients.length;i++){
            total += amounts[i];
        }
        require(_balances[sender] >= total,"total balance not enough");
        for (uint i =0;i<recipients.length;i++){
            address to = recipients[i];
            uint256 amt = amounts[i];
            _balances[sender] -= amt;
            _balances[to] += amt;
            emit Transfer(sender, to, amt);
        }
    }
}

contract TokenSwap {
    event Swap(
        address indexed user,
        address indexed tokenIn,
        address indexed tokenOut,
        uint256 amountIn,
        uint256 amountOut
    );

    IERC20 public immutable tokenIn;
    IERC20 public immutable tokenOut;
    uint256 public rate;        // 1 个最小单位 tokenIn 换 rate 个最小单位 tokenOut
    address public owner;

    error ZeroAmount();
    error InsufficientLiquidity(uint256 need, uint256 have);
    error TransferInFailed();
    error TransferOutFailed();

    constructor(address _tokenIn, address _tokenOut, uint256 _rate) {
        tokenIn = IERC20(_tokenIn);
        tokenOut = IERC20(_tokenOut);
        rate = _rate;
        owner = msg.sender;
    }

    function swap(uint256 amountIn) external returns (uint256 amountOut) {
        if (amountIn == 0) revert ZeroAmount();

        amountOut = amountIn * rate;

        // 先查自己的库存，报错才有意义
        uint256 have = tokenOut.balanceOf(address(this));
        if (have < amountOut) revert InsufficientLiquidity(amountOut, have);

        if (!tokenIn.transferFrom(msg.sender, address(this), amountIn)) revert TransferInFailed();
        if (!tokenOut.transfer(msg.sender, amountOut)) revert TransferOutFailed();

        emit Swap(msg.sender, address(tokenIn), address(tokenOut), amountIn, amountOut);
    }

    /// 补充 tokenOut 流动性
    function addLiquidity(uint256 amount) external {
        require(tokenOut.transferFrom(msg.sender, address(this), amount), "add liquidity failed");
    }

    /// 取出库存
    function withdraw(address to, uint256 amount) external {
        require(msg.sender == owner, "not owner");
        require(tokenOut.transfer(to, amount), "withdraw failed");
    }
}