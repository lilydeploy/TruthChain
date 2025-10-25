# TruthChain 

**Decentralized Journalistic Evidence Ledger on Stacks Blockchain**

TruthChain empowers journalists, investigators, and truth-seekers to anchor evidence with immutable blockchain timestamps. Protect your sources, prove your findings, and establish irrefutable timelines.

## 🌟 Key Capabilities

- **Immutable Timestamping**: Anchor evidence with blockchain-verified timestamps
- **Source Protection**: Hash evidence without revealing sensitive content
- **Instant Verification**: Anyone can verify evidence authenticity
- **Guardian Control**: Only evidence anchors can update their notes
- **Batch Processing**: Anchor up to 10 pieces of evidence simultaneously
- **Transparent Costs**: Clear, predictable anchoring fees

## 📋 Perfect For

- Investigative journalists documenting sources
- News organizations protecting breaking stories
- Whistleblowers establishing evidence timelines
- Legal researchers anchoring case materials
- Academic investigators preserving research data
- Human rights organizations documenting evidence

## 🔧 Core Functions

### Evidence Management

- `anchor-evidence`: Record a single piece of evidence
- `verify-evidence`: Confirm evidence authenticity and details
- `update-note`: Modify evidence notes (guardian only)
- `batch-anchor`: Record multiple evidence pieces at once

### Information Access

- `get-evidence-details`: Retrieve complete evidence information
- `get-evidence-guardian`: Identify who anchored the evidence
- `is-evidence-anchored`: Quick existence verification
- `get-journalist-count`: Count evidence anchored by a journalist
- `get-anchoring-cost`: Current fee per evidence piece
- `get-ledger-summary`: Platform-wide statistics

### Administrative Controls

- `set-anchoring-cost`: Adjust anchoring fees (guardian only)
- `toggle-ledger`: Enable/disable the ledger (guardian only)
- `withdraw-funds`: Extract accumulated fees (guardian only)

## 💰 Cost Structure

- Default anchoring cost: **2.5 STX** per evidence piece
- Batch anchoring: Linear scaling (2.5 STX × quantity)
- Verification: **Always free**

## 🚀 Quick Start

### Anchoring Your First Evidence

1. Collect your evidence (document, image, video, etc.)
2. Generate a SHA-256 checksum of the file
3. Call `anchor-evidence` with checksum and descriptive note
4. Pay the anchoring fee (2.5 STX)
5. Receive immutable blockchain proof

### Example Usage

```clarity
;; Anchor evidence
(contract-call? .truthchain anchor-evidence 
  0xdef456789012345678901234567890123456789012345678901234567890abcd
  "Interview recording - Source A - Corruption allegations - Oct 2025")

;; Verify evidence
(contract-call? .truthchain verify-evidence 
  0xdef456789012345678901234567890123456789012345678901234567890abcd)
```

## 🔒 Security & Privacy

- **Content Privacy**: Only checksums are stored, not actual evidence
- **Guardian Rights**: Only original anchors can modify notes
- **Immutable Timestamps**: Creation time cannot be altered
- **Public Verification**: Anyone can verify without accessing content
- **Emergency Controls**: Ledger guardian can pause for security

## 📊 Evidence Tracking

Monitor your investigative work:
- Total evidence pieces anchored globally
- Individual journalist contribution counts
- Investment in truth preservation
- Real-time ledger operational status

## 🛠️ Technical Specifications

- **Platform**: Stacks Blockchain
- **Language**: Clarity Smart Contract
- **Checksum Format**: 32-byte buffer (SHA-256)
- **Note Length**: Up to 256 ASCII characters
- **Batch Capacity**: 10 evidence pieces per transaction
- **Verification**: Free, unlimited queries

## 📖 Verification Process

Anyone can verify anchored evidence:
1. Obtain the evidence checksum
2. Call `verify-evidence` with the checksum
3. Receive instant confirmation including:
   - Journalist who anchored it
   - Exact anchoring timestamp
   - Blockchain height
   - Evidence note
   - Anchoring fee paid

**No registration required to verify evidence!**

## 🎯 Development Roadmap

- [ ] Multi-journalist collaborative anchoring
- [ ] Evidence chain linking (connecting related pieces)
- [ ] Encrypted metadata storage
- [ ] Evidence transfer for source handoffs
- [ ] API for newsroom integrations
- [ ] Mobile app for field journalists

## 🌐 Real-World Applications

### Investigative Journalism
Anchor interview recordings, documents, and photos as you receive them to prove evidence existed before publication.

### Breaking News
Establish irrefutable timelines by anchoring evidence immediately as stories develop.

### Whistleblower Protection
Hash sensitive documents to prove possession without revealing content until safe to publish.

### Legal Defense
Protect journalists from "after-the-fact" claims by showing evidence existed at specific times.

## 📝 Best Practices

1. **Anchor immediately**: Record evidence as soon as you receive it
2. **Detailed notes**: Include source identifiers, context, and significance
3. **Batch related evidence**: Save fees by anchoring investigation materials together
4. **Verify before publishing**: Show blockchain proof to strengthen credibility
5. **Keep original files**: TruthChain stores checksums, not actual evidence
6. **Document chain of custody**: Update notes as evidence changes hands

## 🔍 Generating Checksums

TruthChain uses SHA-256 checksums. Generate yours using:

**Command Line (Linux/Mac):**
```bash
sha256sum evidence-document.pdf
```

**Command Line (Windows):**
```powershell
certutil -hashfile evidence-document.pdf SHA256
```

**Python:**
```python
import hashlib
with open('evidence-document.pdf', 'rb') as f:
    print(hashlib.sha256(f.read()).hexdigest())
```

**Node.js:**
```javascript
const crypto = require('crypto');
const fs = require('fs');
const hash = crypto.createHash('sha256');
hash.update(fs.readFileSync('evidence-document.pdf'));
console.log(hash.digest('hex'));
```

## 💡 Strategic Use Cases

### Pre-Publication Protection
Anchor all evidence before publishing to protect against legal challenges claiming fabrication.

### Source Timeline Verification
Prove you had information at a specific time, protecting both you and your sources.

### Multi-Party Investigations
Multiple journalists can independently anchor evidence, creating redundant proof.

### Long-Term Investigations
Build an immutable evidence timeline over months or years of investigation.

## ⚠️ Critical Information

- **TruthChain stores checksums, not content**: Keep secure backups of original evidence
- **Checksums are one-way**: Cannot recover original files from blockchain
- **Public ledger**: Checksums and notes are publicly visible (but not content)
- **Permanent records**: Anchored evidence cannot be deleted (by design)
- **Not legal advice**: TruthChain is a tool; consult legal experts for your situation

## 🛡️ Ethical Guidelines

1. **Verify sources**: Only anchor evidence from verified sources
2. **Protect identities**: Never include identifying information in public notes
3. **Respect embargoes**: Consider timing when anchoring embargoed materials
4. **Chain of custody**: Document how evidence was obtained and transferred
5. **Accuracy first**: Only anchor evidence you believe to be authentic

## 📚 Case Studies

### Scenario 1: Government Corruption Investigation
A journalist receives leaked documents showing financial irregularities. By immediately anchoring the checksums, they establish that the evidence existed before any government denials or attempts to discredit the investigation.

### Scenario 2: Corporate Whistleblower
A whistleblower provides internal memos to multiple journalists. Each journalist anchors the evidence independently, creating multiple blockchain proofs that the documents existed before the company's response.

### Scenario 3: Human Rights Documentation
Field workers document atrocities in real-time. Anchoring evidence as it's collected creates an irrefutable timeline that cannot be disputed later.

## 🔗 Integration Examples

### Newsroom Workflow Integration
```clarity
;; Automated anchoring on file upload
(define-public (newsroom-anchor-upload (file-checksum (buff 32)) (reporter-id (string-ascii 256)))
  (contract-call? .truthchain anchor-evidence file-checksum 
    (concat "Reporter: " (concat reporter-id " - Upload automated")))
)
```

### Verification API Endpoint
```javascript
// Express.js example
app.get('/verify/:checksum', async (req, res) => {
  const result = await stacksContract.verifyEvidence(req.params.checksum);
  res.json({
    verified: result !== null,
    details: result
  });
});
```

## 📊 Statistics & Analytics

Track platform usage:
- Global evidence count
- Individual journalist contributions
- Verification frequency
- Anchoring trends over time

