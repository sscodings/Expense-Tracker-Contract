// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Expense.sol";

contract ExpenseTest is Test {

    Expense expense;

    address owner;
    address member1;
    address member2;
    address member3;

    function setUp() public {

        owner = address(1);
        member1 = address(2);
        member2 = address(3);
        member3 = address(4);

        vm.startPrank(owner);
        expense = new Expense();
        vm.stopPrank();
    }

    function testGroupIsCreated() public {

        vm.prank(owner);
        expense.createGroup();

        uint groupId = expense.GroupCount();

        assertEq(groupId, 1);

        address groupOwner = expense.groups(groupId);

        assertEq(groupOwner, owner);
    }

    function testMemberIsAdded() public {

        vm.prank(owner);
        expense.createGroup();

        uint groupId = expense.GroupCount();

        address[] memory members= new address[](2);
        members[0] = member1;
        members[1] = member2;

        vm.prank(owner);
        expense.AddMembers(groupId, members);

        address[] memory groupMembers = expense.getGroupMembers(groupId);

        assertEq(groupMembers.length, 3);

        assertEq(groupMembers[1], member1);
        assertEq(groupMembers[2], member2);
    }

    function testNonOwnerCannotAddMembers() public {

        vm.prank(owner);
        expense.createGroup();

        uint groupId = expense.GroupCount();

        address[] memory members = new address[](1);
        members[0] = member2;

        vm.prank(member2);
        vm.expectRevert("Only owner can add members");

        expense.AddMembers(groupId, members);
    }

    function testAddingExpenses() public{
        vm.prank(owner);
        expense.createGroup();

        uint groupId = expense.GroupCount();

        address[] memory members = new address[](2);
        members[0]=member1;
        members[1]=member2;

        vm.prank(owner);
        expense.AddMembers(groupId,members);

        vm.deal(owner,5 ether);
        vm.prank(owner);
        expense.AddExpense{value:3 ether}(groupId);

        uint debt1 = expense.debts(member1,owner);
        uint debt2 = expense.debts(member2,owner);

        assertEq(debt1,1 ether);
        assertEq(debt2, 1 ether);
    }

    function testrepayDebt() public{
        vm.prank(owner);
        expense.createGroup();

        uint groupId = expense.GroupCount();

        address[] memory members = new address[](2);
        members[0]=member1;
        members[1]= member2;

        vm.prank(owner);
        expense.AddMembers(groupId,members);

        vm.deal(owner,5 ether);
        vm.prank(owner);
        expense.AddExpense{value:3 ether}(groupId);

        uint debt1 = expense.debts(member1,owner);
        uint debt2 = expense.debts(member2,owner);

        vm.deal(member1, 2 ether);
        vm.prank(member1);
        expense.repay{value:1 ether}(groupId,owner);

        uint remainingDebt = expense.debts(member1,owner);
        assertEq(remainingDebt,0);


    }
}