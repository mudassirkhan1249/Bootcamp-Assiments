
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract MultiSigWallet {

    address[] public owners;

    mapping(address => bool) public isOwner;

    uint256 public immutable requiredApprovals;

    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 confirmations;
    }

    Transaction[] public transactions;

    mapping(uint256 => mapping(address => bool))
        public isConfirmed;

    event Deposit(address indexed sender, uint256 amount);

    event TransactionSubmitted(
        uint256 indexed transactionId,
        address indexed proposer,
        address to,
        uint256 value
    );

    event TransactionConfirmed(
        uint256 indexed transactionId,
        address indexed owner
    );

    event ConfirmationRevoked(
        uint256 indexed transactionId,
        address indexed owner
    );

    event TransactionExecuted(
        uint256 indexed transactionId
    );

    modifier onlyOwner() {
        require(isOwner[msg.sender], "Not an owner");
        _;
    }

    constructor(
        address[] memory _owners,
        uint256 _requiredApprovals
    ) {
        require(_owners.length > 0, "No owners");
        require(
            _requiredApprovals > 0 &&
            _requiredApprovals <= _owners.length,
            "Invalid threshold"
        );

        for (uint256 i = 0; i < _owners.length; i++) {
            address owner = _owners[i];

            require(owner != address(0), "Invalid owner");
            require(!isOwner[owner], "Duplicate owner");

            isOwner[owner] = true;
            owners.push(owner);
        }

        requiredApprovals = _requiredApprovals;
    }

    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    function submitTransaction(
        address _to,
        uint256 _value,
        bytes calldata _data
    ) external onlyOwner returns (uint256 txId) {

        require(_to != address(0), "Invalid destination");

        txId = transactions.length;

        transactions.push(
            Transaction({
                to: _to,
                value: _value,
                data: _data,
                executed: false,
                confirmations: 1
            })
        );

        // Proposer automatically confirms.
        isConfirmed[txId][msg.sender] = true;

        emit TransactionSubmitted(
            txId,
            msg.sender,
            _to,
            _value
        );

        emit TransactionConfirmed(txId, msg.sender);
    }

    function confirmTransaction(
        uint256 _txId
    ) external onlyOwner {

        require(
            _txId < transactions.length,
            "Transaction not found"
        );

        Transaction storage txn = transactions[_txId];

        require(!txn.executed, "Already executed");

        require(
            !isConfirmed[_txId][msg.sender],
            "Already confirmed"
        );

        isConfirmed[_txId][msg.sender] = true;
        txn.confirmations++;

        emit TransactionConfirmed(_txId, msg.sender);
    }

    function revokeConfirmation(
        uint256 _txId
    ) external onlyOwner {

        require(
            _txId < transactions.length,
            "Transaction not found"
        );

        Transaction storage txn = transactions[_txId];

        require(!txn.executed, "Already executed");

        require(
            isConfirmed[_txId][msg.sender],
            "Not confirmed"
        );

        isConfirmed[_txId][msg.sender] = false;
        txn.confirmations--;

        emit ConfirmationRevoked(_txId, msg.sender);
    }

    function executeTransaction(
        uint256 _txId
    ) external onlyOwner {

        require(
            _txId < transactions.length,
            "Transaction not found"
        );

        Transaction storage txn = transactions[_txId];

        require(!txn.executed, "Already executed");

        require(
            txn.confirmations >= requiredApprovals,
            "Not enough approvals"
        );

        require(
            address(this).balance >= txn.value,
            "Insufficient balance"
        );

        // Update state before external call.
        txn.executed = true;

        (bool success, ) = txn.to.call{value: txn.value}(
            txn.data
        );

        require(success, "Execution failed");

        emit TransactionExecuted(_txId);
    }

    function getOwners()
        external
        view
        returns (address[] memory)
    {
        return owners;
    }

    function getTransactionCount()
        external
        view
        returns (uint256)
    {
        return transactions.length;
    }

    function getTransaction(
        uint256 _txId
    )
        external
        view
        returns (Transaction memory)
    {
        require(
            _txId < transactions.length,
            "Transaction not found"
        );

        return transactions[_txId];
    }
}
