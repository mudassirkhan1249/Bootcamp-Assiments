// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract MyToken {
    // Token information
    string public name;
    string public symbol;

    uint8 public constant decimals = 18;

    // Total token supply
    uint256 public totalSupply;

    // Account balances
    mapping(address => uint256) public balanceOf;

    // Owner => Spender => Approved amount
    mapping(address => mapping(address => uint256)) public allowance;

    // ERC-20 events
    event Transfer(address indexed from, address indexed to, uint256 value);

    event Approval(address indexed owner, address indexed spender, uint256 value);

    // Constructor
    constructor(string memory name_, string memory symbol_, uint256 initialSupply_) {
        name = name_;
        symbol = symbol_;

        uint256 supply = initialSupply_ * (10 ** decimals);

        _mint(msg.sender, supply);
    }

    // Transfer tokens
    function transfer(address to, uint256 amount) public returns (bool) {
        _transfer(msg.sender, to, amount);

        return true;
    }

    // Approve spender
    function approve(address spender, uint256 amount) public returns (bool) {
        _approve(msg.sender, spender, amount);

        return true;
    }

    // Transfer approved tokens
    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        uint256 currentAllowance = allowance[from][msg.sender];

        require(currentAllowance >= amount, "ERC20: insufficient allowance");

        if (currentAllowance != type(uint256).max) {
            unchecked {
                _approve(from, msg.sender, currentAllowance - amount);
            }
        }

        _transfer(from, to, amount);

        return true;
    }

    // Internal transfer logic
    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "ERC20: transfer from zero address");

        require(to != address(0), "ERC20: transfer to zero address");

        uint256 senderBalance = balanceOf[from];

        require(senderBalance >= amount, "ERC20: insufficient balance");

        unchecked {
            balanceOf[from] = senderBalance - amount;
        }

        balanceOf[to] += amount;

        emit Transfer(from, to, amount);
    }

    // Internal approval logic
    function _approve(address owner, address spender, uint256 amount) internal {
        require(owner != address(0), "ERC20: approve from zero address");

        require(spender != address(0), "ERC20: approve to zero address");

        allowance[owner][spender] = amount;

        emit Approval(owner, spender, amount);
    }

    // Internal mint logic
    function _mint(address account, uint256 amount) internal {
        require(account != address(0), "ERC20: mint to zero address");

        totalSupply += amount;
        balanceOf[account] += amount;

        emit Transfer(address(0), account, amount);
    }
}
