// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title UrbanMove Taxi Services
/// @notice Blockchain-based taxi booking and payment system
/// @dev Manages driver registration, bookings, payments and refunds
contract UrbanMoveTaxi {

    address public owner;
    uint256 public bookingCount;

    // Possible booking statuses
    enum Status {
        Booked,
        Accepted,
        Completed,
        Cancelled
    }

    // Store taxi booking details
    struct Booking {
        address passenger;
        address payable driver;
        uint256 fare;
        Status status;
    }

    mapping(address => bool) public verifiedDrivers;
    mapping(uint256 => Booking) public bookings;

    // Events to record transactions
    event DriverRegistered(address driver);

    event TaxiBooked(
        uint256 bookingId,
        address passenger,
        address driver,
        uint256 fare
    );

    event BookingAccepted(uint256 bookingId);
    event JourneyCompleted(uint256 bookingId);

    event PaymentReleased(
        uint256 bookingId,
        address driver,
        uint256 amount
    );

    event BookingCancelled(
        uint256 bookingId,
        uint256 refund
    );

    // Only the owner can register drivers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // Register a taxi driver
    function registerDriver(address _driver)
        public onlyOwner
    {
        require(_driver != address(0), "Invalid address");
        require(!verifiedDrivers[_driver], "Already registered");

        verifiedDrivers[_driver] = true;

        emit DriverRegistered(_driver);
    }

    // Create a booking and deposit the fare
    function bookTaxi(
        address payable _driver,
        uint256 _fare
    ) public payable {

        require(verifiedDrivers[_driver], "Driver not verified");
        require(msg.sender != _driver, "Invalid passenger");
        require(_fare > 0, "Invalid fare");
        require(msg.value == _fare, "Incorrect payment");

        bookings[bookingCount] = Booking(
            msg.sender,
            _driver,
            _fare,
            Status.Booked
        );

        emit TaxiBooked(
            bookingCount,
            msg.sender,
            _driver,
            _fare
        );

        bookingCount++;
    }

    // Driver accepts the booking
    function acceptBooking(uint256 _bookingId) public {

        require(_bookingId < bookingCount, "Invalid booking");

        Booking storage booking = bookings[_bookingId];

        require(msg.sender == booking.driver, "Only assigned driver");
        require(booking.status == Status.Booked, "Invalid status");

        booking.status = Status.Accepted;

        emit BookingAccepted(_bookingId);
    }

    // Complete the journey and release payment
    function completeJourney(uint256 _bookingId) public {

        require(_bookingId < bookingCount, "Invalid booking");

        Booking storage booking = bookings[_bookingId];

        require(msg.sender == booking.passenger, "Only passenger");
        require(booking.status == Status.Accepted, "Invalid status");

        booking.status = Status.Completed;

        (bool sent, ) = booking.driver.call{
            value: booking.fare
        }("");

        require(sent, "Payment failed");

        emit JourneyCompleted(_bookingId);

        emit PaymentReleased(
            _bookingId,
            booking.driver,
            booking.fare
        );
    }

    // Cancel a booking and refund the passenger
    function cancelBooking(uint256 _bookingId) public {

        require(_bookingId < bookingCount, "Invalid booking");

        Booking storage booking = bookings[_bookingId];

        require(msg.sender == booking.passenger, "Only passenger");
        require(booking.status == Status.Booked, "Cannot cancel");

        booking.status = Status.Cancelled;

        (bool sent, ) = payable(booking.passenger).call{
            value: booking.fare
        }("");

        require(sent, "Refund failed");

        emit BookingCancelled(
            _bookingId,
            booking.fare
        );
    }

    // Display booking information
    function getBooking(uint256 _bookingId)
        public view
        returns (address, address, uint256, Status)
    {
        require(_bookingId < bookingCount, "Invalid booking");

        Booking storage booking = bookings[_bookingId];

        return (
            booking.passenger,
            booking.driver,
            booking.fare,
            booking.status
        );
    }

    // Display the smart contract balance
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
