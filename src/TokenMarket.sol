//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import "lib/forge-std/src/interfaces/IERC20.sol";

contract TokenMarket {
    struct Listing {
        address seller;
        uint256 unitAvailable;
        IERC20 token;

        uint256 numerator;
        uint256 denominator;
    }

    Listing[] listings;

    event ListingChanged(address indexed seller, uint256 indexed index);

    constructor() {}

    function list(IERC20 token, uint256 units, uint256 numerator, uint256 denominator) public {
        Listing memory listing = Listing({
            seller: msg.sender,
            token: token,
            unitAvailable: units,
            numerator: numerator,
            denominator: denominator
        });

        listings.push(listing);

        emit ListingChanged(msg.sender, listings.length - 1);
    }

    function buy(uint256 index, uint256 units) public payable {
        Listing storage listing = listings[index];

        require(listing.unitAvailable >= units);
        listing.unitAvailable -= units;

        require(listing.token.transferFrom(listing.seller, msg.sender, units));

        uint256 cost = (uints * listing.numerator) / listing.denominator;
        
        require(msg.value == cost);

        (bool sent, ) = listing.seller.call{ value: cost }("");

        require(sent, "Transfer failed");

        emit ListingChanged(listing.seller, index);
    }

    function cancel(uint256 index) public {
        require(listings[index].seller == msg.sender);
        delete(listings[index]);

        emit ListingChanged(msg.sender, index);
    }
}