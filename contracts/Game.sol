// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// @title Simple On-Chain Game: Warrior & Cleric (abstraction + interfaces)

interface IAttackable {
    function attack(address target) external;
}

interface IHealable {
    function heal(address target, uint256 amount) external;
}

abstract contract GameCharacter {
    string public name;
    uint256 public health;
    address public owner;

    event DamageTaken(address indexed character, uint256 amount, uint256 newHealth);
    event Healed(address indexed character, uint256 amount, uint256 newHealth);

    constructor(string memory _name, uint256 _health, address _owner) {
        name = _name;
        health = _health;
        owner = _owner;
    }

    function takeDamage(uint256 damage) public virtual {
        if (damage >= health) {
            health = 0;
        } else {
            health -= damage;
        }
        emit DamageTaken(address(this), damage, health);
    }

    function receiveHealing(uint256 amount) public virtual {
        health += amount;
        emit Healed(address(this), amount, health);
    }

    function specialAbility() public virtual;

    function status() public view returns (string memory) {
        return string(abi.encodePacked(name, " [HP: ", uint2str(health), "]"));
    }

    function uint2str(uint _i) internal pure returns (string memory _uintAsString) {
        if (_i == 0) { return "0"; }
        uint j = _i;
        uint len;
        while (j != 0) { len++; j /= 10; }
        bytes memory bstr = new bytes(len);
        uint k = len;
        j = _i;
        while (j != 0) {
            bstr[--k] = bytes1(uint8(48 + j % 10));
            j /= 10;
        }
        return string(bstr);
    }
}

contract Warrior is GameCharacter, IAttackable {
    event Attack(address indexed attacker, address indexed target, uint256 damage);

    uint256 public defaultDamage = 20;

    constructor(string memory _name, uint256 _health, address _owner)
        GameCharacter(_name, _health, _owner)
    {}

    function attack(address target) external override {
        require(msg.sender == owner, "Only owner can command attack");
        require(target != address(0), "Invalid target");
        GameCharacter(target).takeDamage(defaultDamage);
        emit Attack(address(this), target, defaultDamage);
    }

    function specialAbility() public override {
        emit Attack(address(this), address(0), 0);
    }
}

contract Cleric is GameCharacter, IHealable {
    event CastHeal(address indexed caster, address indexed target, uint256 amount);

    constructor(string memory _name, uint256 _health, address _owner)
        GameCharacter(_name, _health, _owner)
    {}

    function heal(address target, uint256 amount) external override {
        require(msg.sender == owner, "Only owner can command healing");
        require(target != address(0), "Invalid target");
        GameCharacter(target).receiveHealing(amount);
        emit CastHeal(address(this), target, amount);
    }

    function specialAbility() public override {
        emit CastHeal(address(this), address(0), 0);
    }
}

contract GameManager {
    address[] public characters;

    event CharacterDeployed(address indexed contractAddress, string kind, string name, address owner);
    event DemoPerformed(address warrior, address cleric);

    function createWarrior(string memory name_, uint256 health_) external returns (address) {
        Warrior w = new Warrior(name_, health_, address(this));
        characters.push(address(w));
        emit CharacterDeployed(address(w), "Warrior", name_, address(this));
        return address(w);
    }

    function createCleric(string memory name_, uint256 health_) external returns (address) {
        Cleric c = new Cleric(name_, health_, address(this));
        characters.push(address(c));
        emit CharacterDeployed(address(c), "Cleric", name_, address(this));
        return address(c);
    }

    function demoHealFlow(address warriorAddr, address clericAddr, uint256 damage, uint256 healAmount) external {
        require(warriorAddr != address(0) && clericAddr != address(0), "Invalid addresses");
        GameCharacter(warriorAddr).takeDamage(damage);
        Cleric(clericAddr).heal(warriorAddr, healAmount);
        emit DemoPerformed(warriorAddr, clericAddr);
    }

    function count() external view returns (uint256) {
        return characters.length;
    }
}
