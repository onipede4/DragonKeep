# DragonKeep - Legendary Dragon Egg Distribution Protocol

A fantasy-themed smart contract for managing dragon hatcheries, distributing legendary dragon eggs, and tracking breeding programs on the Stacks blockchain.

## ✨ Features

### Core Capabilities
- **Hatchery Management** - Establish and operate dragon hatcheries with warden protection
- **Egg Distribution** - Allocate eggs (1-100) to keepers by breed
- **Breed Tracking** - Five legendary dragon breeds with unique properties
- **Incubation Monitoring** - Track master visits and incubation periods
- **Hatching Events** - Execute complete hatching ceremonies
- **Bonding Runes** - Attach mystical notes to egg allocations

### Security Features
- ✅ Warden oversight system (dual-authority protection)
- ✅ Self-allocation prevention
- ✅ Clutch size validation (1-100 eggs)
- ✅ Breed verification
- ✅ Hatched egg protection (immutable after hatching)
- ✅ Total egg overflow prevention

## 📖 Lore & Concept

### The DragonKeep Chronicles

In ancient times, dragon masters discovered the art of preserving dragon essence in crystalline eggs. Each hatchery represents a sacred vault where these precious eggs await the right keeper. Masters must choose wardens—trusted guardians who protect the hatchery and can authorize the final hatching ceremony when all eggs have found their destined keepers.

### Dragon Breeds

Each breed possesses unique characteristics:

- **FIRE** 🔥 - Masters of flame and volcanic power
- **ICE** ❄️ - Wielders of frost and eternal winter
- **STORM** ⚡ - Commanders of thunder and lightning
- **SHADOW** 🌑 - Dwellers of darkness and stealth
- **CELESTIAL** ⭐ - Ancient beings of starlight and cosmic energy

## 📦 Installation

### Prerequisites
```bash
# Install Clarinet
brew install clarinet

# Or using curl
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.7.0/clarinet-macos.tar.gz | tar xz
```

### Quick Start

1. **Create Project**
```bash
clarinet new dragon-keep
cd dragon-keep
```

2. **Add Contract**
```bash
# Copy dragonkeep.clar to contracts/
cp dragonkeep.clar contracts/
```

3. **Verify**
```bash
clarinet check
# Should show: ✓ 0 errors, 0 warnings
```

4. **Deploy**
```bash
# Testnet
clarinet deploy --testnet

# Mainnet
clarinet deploy --mainnet
```

## 📖 Usage Guide

### Step 1: Establish Your Hatchery

Every dragon master must first create a hatchery with a designated warden.

```clarity
;; Establish hatchery with warden protection
(contract-call? .dragonkeep establish-hatchery 'SP2WARDEN_ADDRESS)
```

**Why a Warden?**
- Provides secondary authority
- Prevents single-point-of-failure
- Can execute final hatching ceremony
- Guards against master key compromise

### Step 2: Allocate Dragon Eggs

Distribute your precious eggs to worthy keepers.

```clarity
;; Allocate 10 FIRE dragon eggs with bonding rune
(contract-call? .dragonkeep allocate-eggs
    'SP2KEEPER_ADDRESS
    u10
    "FIRE"
    (some u"Born of volcanic fury, these dragons shall serve the keeper with unwavering loyalty"))
```

**Parameters Explained:**
- `keeper` - Recipient's wallet address
- `count` - Number of eggs (1-100)
- `breed` - Dragon type (FIRE, ICE, STORM, SHADOW, CELESTIAL)
- `rune` - Optional mystical message (max 256 chars)

**Multiple Allocations:**
```clarity
;; You can update a keeper's allocation
;; Previous: 10 FIRE eggs
;; Update: 25 ICE eggs (replaces previous allocation)
(contract-call? .dragonkeep allocate-eggs
    'SP2KEEPER_ADDRESS
    u25
    "ICE"
    (some u"The frost awakens"))
```

### Step 3: Record Master Visits

Track your hatchery maintenance and incubation periods.

```clarity
;; Record visit with custom incubation period (90 days)
(contract-call? .dragonkeep record-visit (some u7776000))

;; Or use default minimum period
(contract-call? .dragonkeep record-visit none)
```

**Incubation Periods:**
- Minimum: 2,592,000 blocks (~30 days)
- Custom: Any valid period
- Purpose: Track hatchery activity and egg maturation

### Step 4: Hatch All Eggs

When all eggs are allocated, the warden performs the hatching ceremony.

```clarity
;; Warden executes the final hatching
(contract-call? .dragonkeep hatch-all-eggs 'SP2MASTER_ADDRESS)
```

**After Hatching:**
- Hatchery becomes permanently sealed
- No more eggs can be allocated
- All records are immutable
- Keepers can claim their dragons (game-specific)

## 📚 Function Reference

### Public Functions

#### `establish-hatchery`
```clarity
(define-public (establish-hatchery (warden principal)) ...)
```
**Purpose:** Create a new dragon hatchery  
**Caller:** Dragon Master  
**Access:** Any principal (once per master)  
**Gas Cost:** ~5,000 µSTX

**Success Response:**
```clarity
(ok true)
```

**Errors:**
- `ERR-INVALID-WARDEN (u305)` - Warden cannot be master
- `ERR-HATCHERY-EXISTS (u301)` - Master already has hatchery

**Example:**
```clarity
(contract-call? .dragonkeep establish-hatchery 'SP2TRUSTED_WARDEN)
```

---

#### `allocate-eggs`
```clarity
(define-public (allocate-eggs 
    (keeper principal) 
    (count uint) 
    (breed (string-ascii 9)) 
    (rune (optional (string-utf8 256)))) ...)
```
**Purpose:** Distribute dragon eggs to keepers  
**Caller:** Dragon Master  
**Access:** Master with active hatchery  
**Gas Cost:** ~8,000 µSTX

**Validation:**
- Keeper ≠ Master
- Count: 1-100
- Breed must be valid
- Total eggs across all keepers ≤ 100
- Hatchery must not be hatched

**Success Response:**
```clarity
(ok true)
```

**Errors:**
- `ERR-HATCHERY-NOT-FOUND (u302)`
- `ERR-INVALID-KEEPER (u303)`
- `ERR-EGGS-HATCHED (u304)`
- `ERR-INVALID-BREED (u306)`
- `ERR-INVALID-CLUTCH (u307)`

---

#### `record-visit`
```clarity
(define-public (record-visit (incubation (optional uint))) ...)
```
**Purpose:** Log master activity and set incubation period  
**Caller:** Dragon Master  
**Access:** Any master  
**Gas Cost:** ~4,000 µSTX

**Parameters:**
- `incubation` - Optional custom period (blocks)
- If none: uses default minimum (2,592,000)

---

#### `hatch-all-eggs`
```clarity
(define-public (hatch-all-eggs (master principal)) ...)
```
**Purpose:** Execute final hatching ceremony  
**Caller:** Warden (must match hatchery warden)  
**Access:** Designated warden only  
**Gas Cost:** ~6,000 µSTX

**Requirements:**
- Caller must be the hatchery's warden
- Hatchery must not be already hatched
- Irreversible operation

**Errors:**
- `ERR-NOT-MASTER (u300)`
- `ERR-HATCHERY-NOT-FOUND (u302)`
- `ERR-EGGS-HATCHED (u304)`

```
## 🔒 Security

### Multi-Layer Protection

1. **Dual Authority System**
   - Master controls allocation
   - Warden controls hatching
   - Prevents unilateral actions
   - Key compromise mitigation

2. **State Protection**
   ```clarity
   ;; Hatched hatcheries are immutable
   (asserts! (not (get all-hatched hatchery)) ERR-EGGS-HATCHED)
   ```

3. **Input Validation**
   ```clarity
   ;; Automatic sanitization
   (define-private (sanitize-clutch (size uint))
       (if (valid-clutch size) size MIN-CLUTCH-SIZE))
   ```

4. **Breed Verification**
   ```clarity
   ;; Whitelist checking
   (define-private (valid-breed (breed (string-ascii 9)))
       (is-some (index-of DRAGON-BREEDS breed)))
   ```

5. **Overflow Prevention**
   ```clarity
   ;; Total eggs cannot exceed 100
   (asserts! (<= (- (+ (get total-eggs hatchery) clean-count) current-count) 
                 MAX-CLUTCH-SIZE) 
             ERR-INVALID-CLUTCH)
   ```

### Attack Vectors & Mitigations

| Attack | Mitigation | Code Reference |
|--------|------------|----------------|
| Self-allocation | Principal comparison | `(not (is-eq keeper master))` |
| Overflow | Math validation | `(<= total MAX-CLUTCH-SIZE)` |
| Replay | State checking | `(not (get all-hatched ...))` |
| Unauthorized hatch | Warden verification | `(is-eq warden (get warden ...))` |
