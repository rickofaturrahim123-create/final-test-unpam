// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PersonalVault {

    // Menyimpan alamat pemilik kontrak.
    address public owner;

    // Menyimpan waktu ketika dana sudah boleh diambil.
    uint256 public unlockTime;

    // Event yang dipanggil saat ada ETH yang berhasil disimpan.
    event Deposit(address indexed sender, uint256 amount);

    // Event yang dipanggil saat seluruh saldo berhasil ditarik.
    event Withdrawal(uint256 amount, uint256 timestamp);

    // Event yang dipanggil saat waktu penguncian diperpanjang.
    event LockExtended(uint256 newUnlockTime);

    // Error ketika dana masih dalam masa penguncian.
    error FundsLocked();

    // Error ketika pemanggil bukan pemilik kontrak.
    error NotOwner();

    // Error ketika waktu unlock tidak valid.
    error InvalidUnlockTime();

    // Modifier agar hanya owner yang dapat menjalankan fungsi tertentu.
    modifier onlyOwner() {
        if (msg.sender != owner) {
            revert NotOwner();
        }
        _;
    }

    // Menginisialisasi owner dan waktu unlock saat kontrak dibuat.
    constructor(uint256 _unlockTime) payable {
        require(
            _unlockTime > block.timestamp,
            "Unlock time must be in the future"
        );

        owner = msg.sender;
        unlockTime = _unlockTime;
    }

    // Menerima ETH dari owner dan mencatatnya sebagai deposit.
    function deposit() external payable onlyOwner {
        emit Deposit(msg.sender, msg.value);
    }

    // Menarik seluruh saldo setelah waktu unlock tercapai.
    function withdraw() external onlyOwner {

        if (block.timestamp < unlockTime) {
            revert FundsLocked();
        }

        uint256 amount = address(this).balance;

        require(amount > 0, "No balance");

        (bool success, ) = payable(owner).call{value: amount}("");

        require(success, "Transfer failed");

        emit Withdrawal(amount, block.timestamp);
    }

    // Memperpanjang waktu unlock dan tidak boleh dipersingkat.
    function extendLock(uint256 newTime)
        external
        onlyOwner
    {
        if (newTime <= unlockTime) {
            revert InvalidUnlockTime();
        }

        unlockTime = newTime;

        emit LockExtended(newTime);
    }

    // Mengembalikan saldo ETH yang tersimpan di kontrak.
    function getBalance()
        external
        view
        returns (uint256)
    {
        return address(this).balance;
    }
}