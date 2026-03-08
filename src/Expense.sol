// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Expense {

    mapping(address => mapping(address => uint)) public debts;

    struct group {
        address owner;
        address[] member;
    }

    mapping(uint => group) public groups;
    uint public groupCount = 0;

    function createGroup() public {
        groupCount++;

        group storage newGroup = groups[groupCount];
        newGroup.owner = msg.sender;
        newGroup.member.push(msg.sender);
    }

    function GroupCount() public view returns(uint) {
        return groupCount;
    }

    function AddMembers(uint groupId, address[] memory _members) public {

        group storage newGroup = groups[groupId];

        require(newGroup.owner == msg.sender, "Only owner can add members");

        for(uint i = 0; i < _members.length; i++) {
            newGroup.member.push(_members[i]);
        }
    }

    function getGroupMembers(uint groupId) public view returns(address[] memory) {
        return groups[groupId].member;
    }

    function AddExpense(uint groupId) public payable {

        group storage newGroup = groups[groupId];

        require(newGroup.owner == msg.sender, "Only owner can call this function");
        require(msg.value > 0, "Expense should be added");

        uint numberOfMembers = newGroup.member.length;
        require(numberOfMembers > 1, "More members required");

        uint debtAmount = msg.value / numberOfMembers;

        for(uint i = 0; i < newGroup.member.length; i++) {

            if(newGroup.member[i] != msg.sender) {
                debts[newGroup.member[i]][msg.sender] += debtAmount;
            }
        }
    }

    function repay(uint groupId, address creditor) public payable {

        require(msg.value > 0, "Amount should be more than 0");

        uint debt = debts[msg.sender][creditor];

        require(debt > 0, "Some debt should be there");
        require(msg.value == debt, "Incorrect repayment amount");

        debts[msg.sender][creditor] = 0;

        (bool success,) = creditor.call{value: msg.value}("");
        require(success, "Transfer failed");
    }
}