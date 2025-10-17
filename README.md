# 🎓 MentorMatch DAO

A decentralized autonomous organization for connecting mentors and mentees with transparent governance, reputation systems, and automated session management on the Stacks blockchain.

## ✨ Features

🎯 **Smart Matching**: Intelligent mentor-mentee pairing based on expertise and interests  
💼 **Session Management**: Complete lifecycle from creation to completion with ratings  
🏆 **Reputation System**: Dynamic reputation scoring with levels and points  
🗺️ **DAO Governance**: Community-driven proposals and voting mechanisms  
💰 **Treasury Management**: Automated fee collection and transparent fund management  
📈 **Analytics Dashboard**: Real-time statistics on sessions, earnings, and member activity  

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/getting-started) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for interaction

### Installation

```bash
git clone <your-repo>
cd mentormatch-dao
clarinet check
```

### Running Tests

```bash
npm install
npm test
```

## 📋 Contract Functions

### 👥 Member Registration

#### `register-mentor`
Register as a mentor with expertise and hourly rate.

```clarity
(contract-call? .mentormatch register-mentor "Blockchain Development" u50)
```

**Parameters:**
- `expertise`: Your area of expertise (max 100 characters)
- `hourly-rate`: Your hourly rate in microSTX

#### `register-mentee`
Register as a mentee with your interests.

```clarity
(contract-call? .mentormatch register-mentee "Learning Smart Contracts")
```

**Parameters:**
- `interests`: Your learning interests (max 100 characters)

### 📏 Session Management

#### `create-session`
Create a mentoring session request.

```clarity
(contract-call? .mentormatch create-session 'ST1MENTOR... u2)
```

**Parameters:**
- `mentor`: Principal address of the mentor
- `duration`: Session duration in hours

#### `accept-session`
Accept a pending session request (mentors only).

```clarity
(contract-call? .mentormatch accept-session u1)
```

#### `complete-session`
Mark a session as completed (mentor or mentee).

```clarity
(contract-call? .mentormatch complete-session u1)
```

#### `rate-session`
Rate a completed session (1-1000 scale).

```clarity
(contract-call? .mentormatch rate-session u1 u800)
```

### 🎯 Matching System

#### `create-match`
Create a mentor-mentee match with compatibility score (admin only).

```clarity
(contract-call? .mentormatch create-match 'ST1MENTOR... 'ST1MENTEE... u850)
```

### 🗺️ DAO Governance

#### `create-proposal`
Submit a governance proposal for community voting.

```clarity
(contract-call? .mentormatch create-proposal "Reduce Session Fees" "Proposal to reduce fees by 50%" u1440)
```

**Parameters:**
- `title`: Proposal title (max 100 characters)
- `description`: Detailed description (max 500 characters)
- `voting-period`: Voting period in blocks (~10 days = 1440 blocks)

#### `vote-proposal`
Vote on an active proposal.

```clarity
(contract-call? .mentormatch vote-proposal u1 true)
```

**Parameters:**
- `proposal-id`: ID of the proposal
- `vote`: `true` for yes, `false` for no

#### `finalize-proposal`
Finalize a proposal after voting period ends.

```clarity
(contract-call? .mentormatch finalize-proposal u1)
```

### 📈 Query Functions

#### `get-mentor`
Get mentor profile information.

```clarity
(contract-call? .mentormatch get-mentor 'ST1MENTOR...)
```

#### `get-mentee`
Get mentee profile information.

```clarity
(contract-call? .mentormatch get-mentee 'ST1MENTEE...)
```

#### `get-session`
Get session details by ID.

```clarity
(contract-call? .mentormatch get-session u1)
```

#### `get-proposal`
Get proposal information by ID.

```clarity
(contract-call? .mentormatch get-proposal u1)
```

#### `get-reputation`
Get member reputation and level.

```clarity
(contract-call? .mentormatch get-reputation 'ST1USER...)
```

#### `get-dao-treasury`
Get current DAO treasury balance.

```clarity
(contract-call? .mentormatch get-dao-treasury)
```

#### `is-dao-member`
Check if a user is a DAO member.

```clarity
(contract-call? .mentormatch is-dao-member 'ST1USER...)
```

### ⚙️ Administration

#### `update-session-fee`
Update the DAO session fee (owner only).

```clarity
(contract-call? .mentormatch update-session-fee u500)
```

#### `withdraw-treasury`
Withdraw funds from DAO treasury (owner only).

```clarity
(contract-call? .mentormatch withdraw-treasury u10000)
```

## 📊 Data Structures

### Mentor Profile
```clarity
{
  expertise: (string-ascii 100),
  hourly-rate: uint,
  total-sessions: uint,
  rating: uint,
  is-active: bool,
  joined-at: uint,
  earnings: uint
}
```

### Mentee Profile
```clarity
{
  interests: (string-ascii 100),
  total-sessions: uint,
  is-active: bool,
  joined-at: uint,
  spent: uint
}
```

### Session Record
```clarity
{
  mentor: principal,
  mentee: principal,
  duration: uint,
  rate: uint,
  status: (string-ascii 20),
  created-at: uint,
  completed-at: (optional uint),
  mentor-rating: (optional uint),
  mentee-rating: (optional uint)
}
```

### DAO Proposal
```clarity
{
  proposer: principal,
  title: (string-ascii 100),
  description: (string-ascii 500),
  votes-for: uint,
  votes-against: uint,
  status: (string-ascii 20),
  created-at: uint,
  voting-deadline: uint
}
```

### Member Reputation
```clarity
{
  total-points: uint,
  level: uint,
  last-activity: uint
}
```

## 🔢 Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Unauthorized access
- `u103`: Resource already exists
- `u104`: Invalid input parameters
- `u105`: Session already active
- `u106`: Insufficient balance
- `u107`: Not a DAO member
- `u108`: Session already completed

## 🏆 Reputation System

### Point Distribution
- **Mentor Registration**: 100 points
- **Mentee Registration**: 50 points
- **Session Completion (Mentor)**: 50 points
- **Session Completion (Mentee)**: 25 points

### Level Calculation
```
level = (total_points ÷ 1000) + 1
```

### Benefits by Level
- **Level 1**: Basic member privileges
- **Level 2**: Enhanced matching priority
- **Level 3+**: Governance voting weight bonus

## 💰 Economics

### Fee Structure
- **DAO Fee**: 10% of session cost
- **Mentor Earnings**: 90% of session cost
- **Default Session Fee**: 1,000 microSTX

### Treasury Usage
- Platform development and maintenance
- Community incentives and rewards
- Governance-approved initiatives

## 🗺️ Governance

### Proposal Types
- Fee structure changes
- Feature additions/modifications
- Treasury fund allocation
- Community guidelines updates

### Voting Process
1. **Proposal Creation**: Any DAO member can create proposals
2. **Voting Period**: Community votes during defined period
3. **Execution**: Passed proposals are implemented

## 🛠️ Development

### Testing

```bash
clarinet test
```

### Console Testing

```bash
clarinet console
```

### Local Development

```bash
clarinet integrate
```

## 📈 Usage Examples

### Complete Mentoring Flow

```clarity
;; 1. Register as mentor
(contract-call? .mentormatch register-mentor "DeFi Expert" u75)

;; 2. Register as mentee
(contract-call? .mentormatch register-mentee "Learning DeFi protocols")

;; 3. Create session
(contract-call? .mentormatch create-session 'ST1MENTOR... u2)

;; 4. Accept session (mentor)
(contract-call? .mentormatch accept-session u1)

;; 5. Complete session
(contract-call? .mentormatch complete-session u1)

;; 6. Rate session
(contract-call? .mentormatch rate-session u1 u900)
```

### Governance Participation

```clarity
;; Create proposal
(contract-call? .mentormatch create-proposal 
  "Implement Referral System" 
  "Add referral bonuses for new member recruitment" 
  u2880)

;; Vote on proposal
(contract-call? .mentormatch vote-proposal u1 true)

;; Finalize after voting period
(contract-call? .mentormatch finalize-proposal u1)
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/enhanced-matching`)
3. Commit your changes (`git commit -m 'Add enhanced matching algorithm'`)
4. Push to the branch (`git push origin feature/enhanced-matching`)
5. Open a Pull Request

## 📄 License

This project is open source and available under the MIT License.

## 🔮 Future Enhancements

- 🤖 AI-powered mentor-mentee matching
- 📱 Mobile app integration
- 🌍 Multi-language support
- 📈 Advanced analytics dashboard
- 🔔 Real-time notification system
- 🏅 Achievement and badge system
- 🔐 Private messaging integration
- 💳 Multi-token payment support

## 🆘 Support

For questions, issues, or contributions:
- 📚 Read the documentation
- 🐛 Report bugs via GitHub issues
- 💬 Join community discussions
- 📧 Contact the development team

---

*"Empowering knowledge transfer through decentralized mentorship."* 🎓✨
