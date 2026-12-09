// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Lesson 09 - Hiding Malicious Code with an External Contract
 * @notice Adapted from Solidity by Example
 *         (https://solidity-by-example.org/hacks/hiding-malicious-code-with-external-contract/), MIT.
 *
 * KEY IDEA
 *   `Bar(addr)` is only a type cast. The compiler trusts you; nothing checks
 *   that the code at `addr` is really Bar. Any contract with a matching
 *   function selector will be called.
 *
 * THE TRICK
 *   The source of Foo looks like it calls the friendly Bar. The deployer
 *   actually passes the address of Mal. Readers of the verified source code
 *   for Foo see only "Bar".
 *
 * HOW TO PROTECT YOURSELF
 *   - Create the dependency inside the constructor (`new Bar()`), see FooSafe.
 *   - Make external addresses `public` and verify the code at those addresses.
 */
contract Bar {
    event Log(string message);

    function log() public {
        emit Log("Bar was called");
    }
}

contract Mal {
    event Log(string message);

    // Same selector as Bar.log(), so Foo happily calls it.
    function log() public {
        emit Log("Mal was called");
        // ... in real life: drain funds, change state, etc.
    }
}

contract Foo {
    Bar bar; // private and unverified - the reader cannot tell what this is

    constructor(address _bar) {
        bar = Bar(_bar);
    }

    function callBar() public {
        bar.log();
    }
}

contract FooSafe {
    Bar public immutable bar = new Bar(); // code is guaranteed to be Bar

    function callBar() public {
        bar.log();
    }
}
