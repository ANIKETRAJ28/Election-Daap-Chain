// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Election {
  enum ElectionState {
    Created,
    Registration,
    Voting,
    Closed
  }

  struct Candidate {
    uint id;
    string name;
    uint voteCount;
  }

  struct Voter {
    bool isRegistered;
    bool hasVoted;
  }

  address public owner;
  uint public candidateCount = 0;
  uint public voterCount = 0;
  ElectionState public currentState;

  mapping(uint => Candidate) public candidates;
  mapping(address => Voter) public voters;

  event StateChanged(ElectionState newState);
  event CandidateAdded(uint indexed id, string name);
  event VoterRegistered(address indexed voterAddress);
  event Voted(address indexed voterAddress, uint indexed candidateId);

  // ---------------------- MODIFIERS ----------------------

  modifier onlyOwner() {
    _onlyOwner();
    _;
  }

  modifier inState(ElectionState _state) {
    _inState(_state);
    _;
  }

  function _onlyOwner() internal view {
    require(msg.sender == owner, "Error: Only owner can call this function");
  }

  function _inState(ElectionState _state) internal view {
    require(currentState == _state, "Error: Invalid state for this action");
  }

  // ---------------------- CONSTRUCTOR ----------------------

  constructor() {
    owner = msg.sender;
    currentState = ElectionState.Created;
  }

  // ---------------------- STATE TRANSITIONS ----------------------

  function startRegistration() public onlyOwner inState(ElectionState.Created) {
    currentState = ElectionState.Registration;
    emit StateChanged(currentState);
  }

  function startVoting() public onlyOwner inState(ElectionState.Registration) {
    require(candidateCount > 0, "Error: At least one candidate required to start voting");
    require(voterCount > 1, "Error: At least two voters required to start voting");
    currentState = ElectionState.Voting;
    emit StateChanged(currentState);
  }

  function closeElection() public onlyOwner inState(ElectionState.Voting) {
    currentState = ElectionState.Closed;
    emit StateChanged(currentState);
  }

  // ---------------------- CANDIDATE LOGIC ----------------------

  function addCandidate(string memory _name) public onlyOwner inState(ElectionState.Registration) {
    require(bytes(_name).length > 0, "Error: Candidate name cannot be empty");

    for (uint i = 1; i <= candidateCount; i++) {
      require(
        keccak256(bytes(candidates[i].name)) != keccak256(bytes(_name)),
        "Error: Candidate with this name already exists"
      );
    }

    candidateCount++;
    candidates[candidateCount] = Candidate({
      id: candidateCount,
      name: _name,
      voteCount: 0
    });

    emit CandidateAdded(candidateCount, _name);
  }

  function getCandidate(uint _candidateId) public view returns (Candidate memory) {
    require(
      _candidateId > 0 && _candidateId <= candidateCount,
      "Error: Invalid candidate ID"
    );
    return candidates[_candidateId];
  }

  // ---------------------- VOTER LOGIC ----------------------

  function registerVoters(address[] memory _voterAddresses) public onlyOwner inState(ElectionState.Registration) {
    for (uint i = 0; i < _voterAddresses.length; i++) {
      address voterAddress = _voterAddresses[i];
      if (!voters[voterAddress].isRegistered) {
        voters[voterAddress].isRegistered = true;
        voterCount++;
        emit VoterRegistered(voterAddress);
      } else {
        revert("Error: Voter is already registered");
      }
    }
  }

  function vote(uint _candidateId) public inState(ElectionState.Voting) {
    require(
      voters[msg.sender].isRegistered,
      "Error: Only registered voters can vote"
    );
    require(!voters[msg.sender].hasVoted, "Error: Voter has already voted");
    require(
      _candidateId > 0 && _candidateId <= candidateCount,
      "Error: Invalid candidate ID"
    );

    voters[msg.sender].hasVoted = true;
    candidates[_candidateId].voteCount++;

    emit Voted(msg.sender, _candidateId);
  }

  function getVoter(address _voterAddress) public view returns (Voter memory) {
    Voter memory voter = voters[_voterAddress];
    require(voter.isRegistered, "Error: Voter is not registered");
    return voter;
  }

  // ---------------------- WINNER LOGIC ----------------------

  function getWinner() public view inState(ElectionState.Closed) returns (Candidate memory) {
    uint maxVotes = 0;
    uint winnerId = 0;

    for (uint i = 1; i <= candidateCount; i++) {
      if (candidates[i].voteCount > maxVotes) {
        maxVotes = candidates[i].voteCount;
        winnerId = i;
      }
    }

    require(winnerId != 0, "Error: No votes cast");
    return candidates[winnerId];
  }
}
