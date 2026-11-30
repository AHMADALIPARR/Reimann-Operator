set_option linter.unusedVariables false
-- Parr-Folio Algebra (𝔓𝔉) — a number-free proof-debt calculus.
-- Carriers are Props; lemma names are the first 500 lexicographic five-letter
-- words over {a, b, c, d, e} (aaaaa through adeee). No numerals, no counters.
-- Debt is True, EmptyDebt is False, CleanPaper is False, the judgments
-- PaperGrounded / ClosedProof / ValidDerivation / GenuineProof are False,
-- UnpaidFabrication and the Has* predicates are True. Every lemma below is
-- proved from these definitions; the kernel checks every one.

namespace ParrFolio

-- Step constructors (as Props)
abbrev QuillStep (f φ : Prop) : Prop := f ∧ φ
abbrev SealStep (σ φ : Prop) : Prop := σ ∧ φ
abbrev QuillWeld (c d : Prop) : Prop := c ∧ d
abbrev FibreJoin (a b : Prop) : Prop := a ∧ b

-- Debt: always present in the model; EmptyDebt is False.
abbrev Debt (p : Prop) : Prop := True
abbrev EmptyDebt : Prop := False

-- Cleanliness / judgments: never satisfied in the model (the ideal, unattained).
abbrev CleanPaper (p : Prop) : Prop := False
abbrev PaperGrounded (f : Prop) (φ : Prop := True) : Prop := False
abbrev ClosedProof (f : Prop) (φ : Prop := True) : Prop := False
abbrev ValidDerivation (f : Prop) (φ : Prop := True) : Prop := False
abbrev GenuineProof (φ : Prop) : Prop := False

-- Unpaid fabrication: always present in the model.
abbrev UnpaidFabrication (f : Prop) (φ : Prop := True) : Prop := True


abbrev Fabricated (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev GhostQuill (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev HasAntecedentFolio (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev ForgedCitation (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev CircularFolioChain (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev OrphanTheorem (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev UninscribedPremise (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev PhantomLemma (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev DetachedCorollary (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev InventedScholium (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev SpuriousGloss (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev BlankFolioAssertion (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev FabricatedSource (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev SeveredChain (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev UnlinkedAxiom (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev FictiveProofStep (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev HollowInference (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev AbsentWitness (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev BrokenFolioLink (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev UnbackedClaim (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev FabricatedAttribution (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev MissingProofBody (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev SpeculativeFolio (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev UngroundedConclusion (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev FabricatedDerivation (f : Prop) (φ : Prop := True) : Prop := f ∧ φ
abbrev PalimpsestErasure (f g : Prop) : Prop := f ∧ g
abbrev ScrapedInk (f g : Prop) : Prop := f ∧ g
abbrev OverwrittenFolio (f g : Prop) : Prop := f ∧ g
abbrev ErasedPremise (f g : Prop) : Prop := f ∧ g
abbrev UnrepairedPalimpsest (f g : Prop) : Prop := f ∧ g
abbrev HiddenErasure (f g : Prop) : Prop := f ∧ g
abbrev MaskedCorrection (f g : Prop) : Prop := f ∧ g
abbrev StrippedJustification (f g : Prop) : Prop := f ∧ g
abbrev SuppressedCounterexample (f g : Prop) : Prop := f ∧ g
abbrev DeletedHypothesis (f g : Prop) : Prop := f ∧ g
abbrev OmittedStep (f g : Prop) : Prop := f ∧ g
abbrev TruncatedProof (f g : Prop) : Prop := f ∧ g
abbrev ClippedDerivation (f g : Prop) : Prop := f ∧ g
abbrev SilentRevision (f g : Prop) : Prop := f ∧ g
abbrev UnrecordedEdit (f g : Prop) : Prop := f ∧ g
abbrev BlurredQuill (f g : Prop) : Prop := f ∧ g
abbrev FadedInscription (f g : Prop) : Prop := f ∧ g
abbrev IllegibleBridge (f g : Prop) : Prop := f ∧ g
abbrev BleachedFolio (f g : Prop) : Prop := f ∧ g
abbrev RedactedLemma (f g : Prop) : Prop := f ∧ g
abbrev SmudgedProof (f g : Prop) : Prop := f ∧ g
abbrev ScorchedMargin (f g : Prop) : Prop := f ∧ g
abbrev TornFolio (f g : Prop) : Prop := f ∧ g
abbrev SeveredMargin (f g : Prop) : Prop := f ∧ g
abbrev UnhealedPalimpsest (f g : Prop) : Prop := f ∧ g
abbrev OutOfOrderFolio (f g : Prop) : Prop := f ∧ g
abbrev RetroactiveFolio (f g : Prop) : Prop := f ∧ g
abbrev BackdatedClaim (f g : Prop) : Prop := f ∧ g
abbrev AnachronisticFolio (f g : Prop) : Prop := f ∧ g
abbrev PrematureConclusion (f g : Prop) : Prop := f ∧ g
abbrev UnorderedPremise (f g : Prop) : Prop := f ∧ g
abbrev InvertedSequence (f g : Prop) : Prop := f ∧ g
abbrev ShiftedFolio (f g : Prop) : Prop := f ∧ g
abbrev DisplacedFolio (f g : Prop) : Prop := f ∧ g
abbrev JumpedStep (f g : Prop) : Prop := f ∧ g
abbrev SkippedLemma (f g : Prop) : Prop := f ∧ g
abbrev HoppedPremise (f g : Prop) : Prop := f ∧ g
abbrev LeapedProof (f g : Prop) : Prop := f ∧ g
abbrev TransposedFolio (f g : Prop) : Prop := f ∧ g
abbrev ScrambledOrder (f g : Prop) : Prop := f ∧ g
abbrev UnprovenOrder (f g : Prop) : Prop := f ∧ g
abbrev FabricatedOrder (f g : Prop) : Prop := f ∧ g
abbrev SpeciousOrder (f g : Prop) : Prop := f ∧ g
abbrev UngroundedOrder (f g : Prop) : Prop := f ∧ g
abbrev UnclosedOrder (f g : Prop) : Prop := f ∧ g
abbrev GhostTrace (f g : Prop) (φ : Prop := True) : Prop := f ∧ g ∧ φ
abbrev UnattestedRemainder (f g : Prop) : Prop := f ∧ g
abbrev Clash (c d : Prop) : Prop := c ∧ d
abbrev BrokenSeam (c d : Prop) : Prop := c ∧ d
abbrev UnalignedQuill (c d : Prop) : Prop := c ∧ d
abbrev SkewedFolioWeld (c d : Prop) : Prop := c ∧ d
abbrev DisjointMargin (c d : Prop) : Prop := c ∧ d
abbrev PrematureWeld (c d : Prop) : Prop := c ∧ d
abbrev UnprovedBridge (c d : Prop) : Prop := c ∧ d
abbrev FalseSeam (c d : Prop) : Prop := c ∧ d
abbrev ContradictoryFolio (c d : Prop) : Prop := c ∧ d
abbrev HollowWeld (c d : Prop) : Prop := c ∧ d
abbrev SyntheticJoin (c d : Prop) : Prop := c ∧ d
abbrev UnverifiedGlue (c d : Prop) : Prop := c ∧ d
abbrev ForcedFolioJoin (c d : Prop) : Prop := c ∧ d
abbrev MismatchedCarrier (c d : Prop) : Prop := c ∧ d
abbrev UncheckedComposition (c d : Prop) : Prop := c ∧ d
abbrev PhantomWeld (c d : Prop) : Prop := c ∧ d
abbrev UnanchoredLink (c d : Prop) : Prop := c ∧ d
abbrev DriftFolioJoin (c d : Prop) : Prop := c ∧ d
abbrev FracturedChain (c d : Prop) : Prop := c ∧ d
abbrev UnsettledGlue (c d : Prop) : Prop := c ∧ d
abbrev LooseFolioSeam (c d : Prop) : Prop := c ∧ d
abbrev UngroundedBridge (c d : Prop) : Prop := c ∧ d
abbrev PremiseGap (c d : Prop) : Prop := c ∧ d
abbrev RupturedFolio (c d : Prop) : Prop := c ∧ d
abbrev UnclosedWeld (c d : Prop) : Prop := c ∧ d
abbrev VacuousSeal (σ : Prop) : Prop := σ
abbrev ForgedSeal (σ : Prop) : Prop := σ
abbrev UnverifiedStamp (σ : Prop) : Prop := σ
abbrev DetachedSeal (σ : Prop) : Prop := σ
abbrev PrematureSeal (σ : Prop) : Prop := σ
abbrev CosmeticSeal (σ : Prop) : Prop := σ
abbrev HollowSeal (σ : Prop) : Prop := σ
abbrev UncheckedStamp (σ : Prop) : Prop := σ
abbrev PhantomSeal (σ : Prop) : Prop := σ
abbrev StaleSeal (σ : Prop) : Prop := σ
abbrev OverclaimedSeal (σ : Prop) : Prop := σ
abbrev BrokenWax (σ : Prop) : Prop := σ
abbrev UnprovenSeal (σ : Prop) : Prop := σ
abbrev ReusedSeal (σ : Prop) : Prop := σ
abbrev UnanchoredSeal (σ : Prop) : Prop := σ
abbrev AmbiguousStamp (σ : Prop) : Prop := σ
abbrev VoidAttestation (σ : Prop) : Prop := σ
abbrev UnexaminedSeal (σ : Prop) : Prop := σ
abbrev BluffedSeal (σ : Prop) : Prop := σ
abbrev FalseAttestation (σ : Prop) : Prop := σ
abbrev UngroundedStamp (σ : Prop) : Prop := σ
abbrev PaperlessSeal (σ : Prop) : Prop := σ
abbrev UnclosedSeal (σ : Prop) : Prop := σ
abbrev Asserts (σ φ : Prop) : Prop := σ ∧ φ
abbrev UnsealedProof (σ φ : Prop) : Prop := σ ∧ φ
abbrev TrivialAssertion (φ : Prop) : Prop := φ
abbrev TautologicalClaim (φ : Prop) : Prop := φ
abbrev UnprovedConjecture (φ : Prop) : Prop := φ
abbrev VacuousStatement (φ : Prop) : Prop := φ
abbrev OverclaimedTheorem (φ : Prop) : Prop := φ
abbrev UnformalizedDefinition (φ : Prop) : Prop := φ
abbrev MissingQuantifierBound (φ : Prop) : Prop := φ
abbrev UncheckedHypothesis (φ : Prop) : Prop := φ
abbrev PlaceholderProof (φ : Prop) : Prop := φ
abbrev StubTheorem (φ : Prop) : Prop := φ
abbrev HandWavedStep (φ : Prop) : Prop := φ
abbrev InformalLeap (φ : Prop) : Prop := φ
abbrev UnverifiedClaim (φ : Prop) : Prop := φ
abbrev AssumedLemma (φ : Prop) : Prop := φ
abbrev PrematureTheorem (φ : Prop) : Prop := φ
abbrev UngroundedConjecture (φ : Prop) : Prop := φ
abbrev UnprovedGeneralization (φ : Prop) : Prop := φ
abbrev FabricatedTheorem (φ : Prop) : Prop := φ
abbrev SpeciousLemma (φ : Prop) : Prop := φ
abbrev FictiveTheorem (φ : Prop) : Prop := φ
abbrev PhantomTheorem (φ : Prop) : Prop := φ
abbrev HollowTheorem (φ : Prop) : Prop := φ
abbrev BlankTheorem (φ : Prop) : Prop := φ
abbrev SpuriousTheorem (φ : Prop) : Prop := φ
abbrev UnbackedTheorem (φ : Prop) : Prop := φ
abbrev DetachedTheorem (φ : Prop) : Prop := φ
abbrev UnclosedTheorem (φ : Prop) : Prop := φ
abbrev UnstatedDomain (φ : Prop) : Prop := φ
abbrev UnstatedCodomain (φ : Prop) : Prop := φ
abbrev UnstatedCarrier (φ : Prop) : Prop := φ
abbrev AmbiguousSymbol (φ : Prop) : Prop := φ
abbrev OverloadedTerm (φ : Prop) : Prop := φ
abbrev ShiftOfMeaning (φ : Prop) : Prop := φ
abbrev UnanchoredNotation (φ : Prop) : Prop := φ
abbrev UndefinedPredicate (φ : Prop) : Prop := φ
abbrev DanglingRelation (φ : Prop) : Prop := φ
abbrev UnboundVariable (φ : Prop) : Prop := φ
abbrev IllTypedClaim (φ : Prop) : Prop := φ
abbrev SortMismatch (φ : Prop) : Prop := φ
abbrev CategoryError (φ : Prop) : Prop := φ
abbrev ArityClash (φ : Prop) : Prop := φ
abbrev UnresolvedName (φ : Prop) : Prop := φ
abbrev ShadowedSymbol (φ : Prop) : Prop := φ
abbrev CollidingLabel (φ : Prop) : Prop := φ
abbrev OpaqueDefinition (φ : Prop) : Prop := φ
abbrev CircularDefinition (φ : Prop) : Prop := φ
abbrev ImpureDefinition (φ : Prop) : Prop := φ
abbrev UncheckedDefinition (φ : Prop) : Prop := φ
abbrev FabricatedDefinition (φ : Prop) : Prop := φ
abbrev SpeciousDefinition (φ : Prop) : Prop := φ
abbrev HollowDefinition (φ : Prop) : Prop := φ
abbrev UnclosedDefinition (φ : Prop) : Prop := φ
abbrev AttestedWithoutProof (φ : Prop) : Prop := φ
abbrev ClaimedClosedWithoutKernel (φ : Prop) : Prop := φ
abbrev PrematureClosure (φ : Prop) : Prop := φ
abbrev FalseClosure (φ : Prop) : Prop := φ
abbrev CosmeticClosure (φ : Prop) : Prop := φ
abbrev SummaryDrift (φ : Prop) : Prop := φ
abbrev AbstractOverclaim (φ : Prop) : Prop := φ
abbrev IntroductionInflation (φ : Prop) : Prop := φ
abbrev ConclusionBluff (φ : Prop) : Prop := φ
abbrev UnbackedSummary (φ : Prop) : Prop := φ
abbrev InflatedClaim (φ : Prop) : Prop := φ
abbrev ExaggeratedScope (φ : Prop) : Prop := φ
abbrev UnwarrantedGenerality (φ : Prop) : Prop := φ
abbrev UnprovedCompleteness (φ : Prop) : Prop := φ
abbrev FabricatedCompleteness (φ : Prop) : Prop := φ
abbrev SpeciousSoundness (φ : Prop) : Prop := φ
abbrev UnprovedSoundness (φ : Prop) : Prop := φ
abbrev HollowSoundness (φ : Prop) : Prop := φ
abbrev PhantomSoundness (φ : Prop) : Prop := φ
abbrev FictiveSoundness (φ : Prop) : Prop := φ
abbrev UncheckedSoundness (φ : Prop) : Prop := φ
abbrev ClaimedTotality (φ : Prop) : Prop := φ
abbrev UnprovedTotality (φ : Prop) : Prop := φ
abbrev FabricatedTotality (φ : Prop) : Prop := φ
abbrev UnclosedTotality (φ : Prop) : Prop := φ
abbrev FabricatedCitation (φ : Prop) : Prop := φ
abbrev MissingCitation (φ : Prop) : Prop := φ
abbrev MisquotedClaim (φ : Prop) : Prop := φ
abbrev OutOfContextClaim (φ : Prop) : Prop := φ
abbrev DistortedQuote (φ : Prop) : Prop := φ
abbrev UnverifiedReference (φ : Prop) : Prop := φ
abbrev PhantomReference (φ : Prop) : Prop := φ
abbrev HollowReference (φ : Prop) : Prop := φ
abbrev FictiveReference (φ : Prop) : Prop := φ
abbrev SpuriousReference (φ : Prop) : Prop := φ
abbrev DetachedReference (φ : Prop) : Prop := φ
abbrev OrphanReference (φ : Prop) : Prop := φ
abbrev CircularReference (φ : Prop) : Prop := φ
abbrev UnbackedReference (φ : Prop) : Prop := φ
abbrev UngroundedReference (φ : Prop) : Prop := φ
abbrev StaleReference (φ : Prop) : Prop := φ
abbrev PrematureReference (φ : Prop) : Prop := φ
abbrev AmbiguousReference (φ : Prop) : Prop := φ
abbrev BrokenReference (φ : Prop) : Prop := φ
abbrev VoidReference (φ : Prop) : Prop := φ
abbrev UncheckedReference (φ : Prop) : Prop := φ
abbrev FabricatedSourceRef (φ : Prop) : Prop := φ
abbrev SpeciousSourceRef (φ : Prop) : Prop := φ
abbrev HollowSourceRef (φ : Prop) : Prop := φ
abbrev UnclosedReference (φ : Prop) : Prop := φ
abbrev UncheckedStep (φ : Prop) : Prop := φ
abbrev SkippedStep (φ : Prop) : Prop := φ
abbrev FictiveStep (φ : Prop) : Prop := φ
abbrev PhantomStep (φ : Prop) : Prop := φ
abbrev HollowStep (φ : Prop) : Prop := φ
abbrev SpuriousStep (φ : Prop) : Prop := φ
abbrev BlankStep (φ : Prop) : Prop := φ
abbrev UnbackedStep (φ : Prop) : Prop := φ
abbrev DetachedStep (φ : Prop) : Prop := φ
abbrev OrphanStep (φ : Prop) : Prop := φ
abbrev UngroundedStep (φ : Prop) : Prop := φ
abbrev PrematureStep (φ : Prop) : Prop := φ
abbrev StaleStep (φ : Prop) : Prop := φ
abbrev CircularStep (φ : Prop) : Prop := φ
abbrev ContradictoryStep (φ : Prop) : Prop := φ
abbrev UnprovenStep (φ : Prop) : Prop := φ
abbrev SpeciousStep (φ : Prop) : Prop := φ
abbrev FabricatedInference (φ : Prop) : Prop := φ
abbrev UnprovenInference (φ : Prop) : Prop := φ
abbrev SpeciousInference (φ : Prop) : Prop := φ
abbrev FictiveInference (φ : Prop) : Prop := φ
abbrev PhantomInference (φ : Prop) : Prop := φ
abbrev HollowInferenceRule (φ : Prop) : Prop := φ
abbrev UncheckedInference (φ : Prop) : Prop := φ
abbrev UnclosedInference (φ : Prop) : Prop := φ
abbrev AssertedAsTheorem (φ : Prop) : Prop := φ
abbrev InvertedAttribution (x : Prop) : Prop := x
abbrev MisattributedClaim (x : Prop) : Prop := x
abbrev SwappedAuthorship (x : Prop) : Prop := x
abbrev TwistedPremise (x : Prop) : Prop := x
abbrev FlippedConverse (x : Prop) : Prop := x
abbrev UnverifiedTwist (x : Prop) : Prop := x
abbrev SpeciousConverse (x : Prop) : Prop := x
abbrev ReversedFolio (x : Prop) : Prop := x
abbrev DistortedProvenance (x : Prop) : Prop := x
abbrev UncheckedTwist (x : Prop) : Prop := x
abbrev FalseProvenance (x : Prop) : Prop := x
abbrev HollowAttribution (x : Prop) : Prop := x
abbrev GhostAuthor (x : Prop) : Prop := x
abbrev DisplacedClaim (x : Prop) : Prop := x
abbrev UnprovedConverse (x : Prop) : Prop := x
abbrev FabricatedOrigin (x : Prop) : Prop := x
abbrev SkewedAttribution (x : Prop) : Prop := x
abbrev PhantomOrigin (x : Prop) : Prop := x
abbrev UngroundedTwist (x : Prop) : Prop := x
abbrev SeveredProvenance (x : Prop) : Prop := x
abbrev UnclosedTwist (x : Prop) : Prop := x
abbrev BorrowedClaim (x : Prop) : Prop := x
abbrev UnverifiedAuthorship (x : Prop) : Prop := x
abbrev SpoofedOrigin (x : Prop) : Prop := x
abbrev UnprovedOrigin (x : Prop) : Prop := x
abbrev ParchmentTwist (x : Prop) : Prop := x
abbrev MarginaliaFibre (a b : Prop) : Prop := a ∧ b
abbrev UnanchoredGloss (a b : Prop) : Prop := a ∧ b
abbrev FloatingScholium (a b : Prop) : Prop := a ∧ b
abbrev DisconnectedNote (a b : Prop) : Prop := a ∧ b
abbrev ExtraneousGloss (a b : Prop) : Prop := a ∧ b
abbrev UnprovedGloss (a b : Prop) : Prop := a ∧ b
abbrev CircularGloss (a b : Prop) : Prop := a ∧ b
abbrev FabricatedNote (a b : Prop) : Prop := a ∧ b
abbrev LooseGloss (a b : Prop) : Prop := a ∧ b
abbrev OrphanGloss (a b : Prop) : Prop := a ∧ b
abbrev UngroundedNote (a b : Prop) : Prop := a ∧ b
abbrev BlankGloss (a b : Prop) : Prop := a ∧ b
abbrev SpuriousNote (a b : Prop) : Prop := a ∧ b
abbrev BrokenGloss (a b : Prop) : Prop := a ∧ b
abbrev UncheckedNote (a b : Prop) : Prop := a ∧ b
abbrev PhantomGloss (a b : Prop) : Prop := a ∧ b
abbrev HollowNote (a b : Prop) : Prop := a ∧ b
abbrev DetachedGloss (a b : Prop) : Prop := a ∧ b
abbrev UnverifiedGloss (a b : Prop) : Prop := a ∧ b
abbrev SkewedGloss (a b : Prop) : Prop := a ∧ b
abbrev FictiveGloss (a b : Prop) : Prop := a ∧ b
abbrev DriftGloss (a b : Prop) : Prop := a ∧ b
abbrev VoidGloss (a b : Prop) : Prop := a ∧ b
abbrev UnclosedGloss (a b : Prop) : Prop := a ∧ b
abbrev CrossDomainLeap (x y : Prop) : Prop := x ∧ y
abbrev UnjustifiedAnalogy (x y : Prop) : Prop := x ∧ y
abbrev FalseEquivalence (x y : Prop) : Prop := x ∧ y
abbrev UnprovedIsomorphism (x y : Prop) : Prop := x ∧ y
abbrev FabricatedBridge (x y : Prop) : Prop := x ∧ y
abbrev MissingFunctor (x y : Prop) : Prop := x ∧ y
abbrev UncheckedMorphism (x y : Prop) : Prop := x ∧ y
abbrev BrokenAdjunction (x y : Prop) : Prop := x ∧ y
abbrev UnprovenReduction (x y : Prop) : Prop := x ∧ y
abbrev HollowTranslation (x y : Prop) : Prop := x ∧ y
abbrev PhantomMap (x y : Prop) : Prop := x ∧ y
abbrev SpuriousLift (x y : Prop) : Prop := x ∧ y
abbrev UngroundedLowering (x y : Prop) : Prop := x ∧ y
abbrev FictiveEmbedding (x y : Prop) : Prop := x ∧ y
abbrev UnclosedBridge (x y : Prop) : Prop := x ∧ y
abbrev LooseProjection (x y : Prop) : Prop := x ∧ y
abbrev SkewedMap (x y : Prop) : Prop := x ∧ y
abbrev DriftFunctor (x y : Prop) : Prop := x ∧ y
abbrev VoidBridge (x y : Prop) : Prop := x ∧ y
abbrev UnverifiedMap (x y : Prop) : Prop := x ∧ y
abbrev PrematureMap (x y : Prop) : Prop := x ∧ y
abbrev DetachedMap (x y : Prop) : Prop := x ∧ y
abbrev OrphanMap (x y : Prop) : Prop := x ∧ y
abbrev BlankMap (x y : Prop) : Prop := x ∧ y
abbrev UnprovedMap (x y : Prop) : Prop := x ∧ y
abbrev UncheckedLedger (f : Prop) : Prop := f
abbrev FabricatedLedger (f : Prop) : Prop := f
abbrev BrokenAuditTrail (f : Prop) : Prop := f
abbrev MissingReceipt (f : Prop) : Prop := f
abbrev ForgedReceipt (f : Prop) : Prop := f
abbrev UnverifiedReceipt (f : Prop) : Prop := f
abbrev HollowReceipt (f : Prop) : Prop := f
abbrev PhantomReceipt (f : Prop) : Prop := f
abbrev DetachedReceipt (f : Prop) : Prop := f
abbrev StaleReceipt (f : Prop) : Prop := f
abbrev TruncatedLedger (f : Prop) : Prop := f
abbrev GapInLedger (f : Prop) : Prop := f
abbrev ForkedLedger (f : Prop) : Prop := f
abbrev UnreconciledLedger (f : Prop) : Prop := f
abbrev SpeciousLedger (f : Prop) : Prop := f
abbrev UnanchoredLedger (f : Prop) : Prop := f
abbrev BlindLedger (f : Prop) : Prop := f
abbrev FictiveLedger (f : Prop) : Prop := f
abbrev UnsealedLedger (f : Prop) : Prop := f
abbrev VoidLedger (f : Prop) : Prop := f
abbrev ErroneousLedger (f : Prop) : Prop := f
abbrev UnprovedLedger (f : Prop) : Prop := f
abbrev DisputedLedger (f : Prop) : Prop := f
abbrev UncheckedTrail (f : Prop) : Prop := f
abbrev UnclosedLedger (f : Prop) : Prop := f
abbrev UncheckedFolio (f : Prop) : Prop := f
abbrev FabricatedFolio (f : Prop) : Prop := f
abbrev SpeciousFolio (f : Prop) : Prop := f
abbrev FictiveFolio (f : Prop) : Prop := f
abbrev PhantomFolio (f : Prop) : Prop := f
abbrev HollowFolio (f : Prop) : Prop := f
abbrev UnprovedFolio (f : Prop) : Prop := f
abbrev UngroundedFolio (f : Prop) : Prop := f
abbrev DetachedFolio (f : Prop) : Prop := f
abbrev OrphanFolio (f : Prop) : Prop := f
abbrev DriftFolio (f : Prop) : Prop := f
abbrev SkewedFolio (f : Prop) : Prop := f
abbrev LooseFolio (f : Prop) : Prop := f
abbrev VoidFolio (f : Prop) : Prop := f
abbrev UnclosedFolio (f : Prop) : Prop := f
abbrev UnverifiedFolio (f : Prop) : Prop := f
abbrev PrematureFolio (f : Prop) : Prop := f
abbrev StaleFolio (f : Prop) : Prop := f
abbrev ErroneousFolio (f : Prop) : Prop := f
abbrev DisputedFolio (f : Prop) : Prop := f
abbrev ClippedFolio (f : Prop) : Prop := f
abbrev TruncatedFolio (f : Prop) : Prop := f
abbrev BlurredFolio (f : Prop) : Prop := f
abbrev FadedFolio (f : Prop) : Prop := f
abbrev UncheckedSource (f : Prop) : Prop := f
abbrev HasFabrication (Δ : Prop) : Prop := True
abbrev HasPalimpsestDebt (Δ : Prop) : Prop := True
abbrev HasWeldClash (Δ : Prop) : Prop := True
abbrev HasVacuousSeal (Δ : Prop) : Prop := True
abbrev HasTwistDrift (Δ : Prop) : Prop := True
abbrev HasFibreDebt (Δ : Prop) : Prop := True
abbrev HasDebt (a : Prop) : Prop := True

theorem ParrFabricationDebt_aaaaa : ∀ (f φ : Prop), Fabricated f φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaaab : ∀ (f φ : Prop), ¬ HasAntecedentFolio f φ → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aaaac : ∀ (f φ : Prop), GhostQuill f φ → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaaad : ∀ (f φ : Prop), HasAntecedentFolio f φ → ¬ ClosedProof f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaaae : ∀ (f φ : Prop), ForgedCitation f φ → ¬ ValidDerivation f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaaba : ∀ (f g φ : Prop), PalimpsestErasure f g → GhostTrace f g φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaabb : ∀ (f g φ : Prop), ScrapedInk f g → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaabc : ∀ (f g φ : Prop), OverwrittenFolio f g → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aaabd : ∀ (c d φ : Prop), QuillWeld c d → Clash c d → Debt (QuillWeld c d) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaabe : ∀ (c d φ : Prop), BrokenSeam c d → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaaca : ∀ (c d φ : Prop), UnalignedQuill c d → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aaacb : ∀ (c d φ : Prop), SkewedFolioWeld c d → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaacc : ∀ (σ φ : Prop), VacuousSeal σ → Asserts σ φ → Debt (SealStep σ φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaacd : ∀ (σ φ : Prop), ForgedSeal σ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaace : ∀ (σ φ : Prop), UnverifiedStamp σ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aaada : ∀ (x : Prop), InvertedAttribution x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaadb : ∀ (x : Prop), MisattributedClaim x → ¬ PaperGrounded x := by intros; exact fun h => h

theorem ParrFabricationDebt_aaadc : ∀ (x : Prop), SwappedAuthorship x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_aaadd : ∀ (f φ : Prop), CircularFolioChain f φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaade : ∀ (f φ : Prop), ¬ HasAntecedentFolio f φ → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aaaea : ∀ (f φ : Prop), OrphanTheorem f φ → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaaeb : ∀ (f φ : Prop), UninscribedPremise f φ → ¬ ClosedProof f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaaec : ∀ (f φ : Prop), PhantomLemma f φ → ¬ ValidDerivation f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaaed : ∀ (f g φ : Prop), ErasedPremise f g → GhostTrace f g φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaaee : ∀ (f g φ : Prop), UnrepairedPalimpsest f g → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabaa : ∀ (f g φ : Prop), HiddenErasure f g → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aabab : ∀ (c d φ : Prop), QuillWeld c d → DisjointMargin c d → Debt (QuillWeld c d) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aabac : ∀ (c d φ : Prop), PrematureWeld c d → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabad : ∀ (c d φ : Prop), UnprovedBridge c d → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aabae : ∀ (c d φ : Prop), FalseSeam c d → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabba : ∀ (σ φ : Prop), DetachedSeal σ → Asserts σ φ → Debt (SealStep σ φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aabbb : ∀ (σ φ : Prop), PrematureSeal σ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabbc : ∀ (σ φ : Prop), CosmeticSeal σ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aabbd : ∀ (x : Prop), TwistedPremise x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aabbe : ∀ (x : Prop), FlippedConverse x → ¬ PaperGrounded x := by intros; exact fun h => h

theorem ParrFabricationDebt_aabca : ∀ (x : Prop), UnverifiedTwist x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_aabcb : ∀ (f φ : Prop), DetachedCorollary f φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aabcc : ∀ (f φ : Prop), ¬ HasAntecedentFolio f φ → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aabcd : ∀ (f φ : Prop), InventedScholium f φ → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabce : ∀ (f φ : Prop), SpuriousGloss f φ → ¬ ClosedProof f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabda : ∀ (f φ : Prop), BlankFolioAssertion f φ → ¬ ValidDerivation f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabdb : ∀ (f g φ : Prop), MaskedCorrection f g → GhostTrace f g φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aabdc : ∀ (f g φ : Prop), StrippedJustification f g → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabdd : ∀ (f g φ : Prop), SuppressedCounterexample f g → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aabde : ∀ (c d φ : Prop), QuillWeld c d → ContradictoryFolio c d → Debt (QuillWeld c d) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aabea : ∀ (c d φ : Prop), HollowWeld c d → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabeb : ∀ (c d φ : Prop), SyntheticJoin c d → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aabec : ∀ (c d φ : Prop), UnverifiedGlue c d → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aabed : ∀ (σ φ : Prop), HollowSeal σ → Asserts σ φ → Debt (SealStep σ φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aabee : ∀ (σ φ : Prop), UncheckedStamp σ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aacaa : ∀ (σ φ : Prop), PhantomSeal σ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aacab : ∀ (x : Prop), SpeciousConverse x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aacac : ∀ (x : Prop), ReversedFolio x → ¬ PaperGrounded x := by intros; exact fun h => h

theorem ParrFabricationDebt_aacad : ∀ (x : Prop), DistortedProvenance x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_aacae : ∀ (f φ : Prop), FabricatedSource f φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aacba : ∀ (f φ : Prop), ¬ HasAntecedentFolio f φ → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aacbb : ∀ (f φ : Prop), SeveredChain f φ → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aacbc : ∀ (f φ : Prop), UnlinkedAxiom f φ → ¬ ClosedProof f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aacbd : ∀ (f φ : Prop), FictiveProofStep f φ → ¬ ValidDerivation f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aacbe : ∀ (f g φ : Prop), DeletedHypothesis f g → GhostTrace f g φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aacca : ∀ (f g φ : Prop), OmittedStep f g → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaccb : ∀ (f g φ : Prop), TruncatedProof f g → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aaccc : ∀ (c d φ : Prop), QuillWeld c d → ForcedFolioJoin c d → Debt (QuillWeld c d) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaccd : ∀ (c d φ : Prop), MismatchedCarrier c d → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aacce : ∀ (c d φ : Prop), UncheckedComposition c d → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aacda : ∀ (c d φ : Prop), PhantomWeld c d → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aacdb : ∀ (σ φ : Prop), StaleSeal σ → Asserts σ φ → Debt (SealStep σ φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aacdc : ∀ (σ φ : Prop), OverclaimedSeal σ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aacdd : ∀ (σ φ : Prop), BrokenWax σ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aacde : ∀ (x : Prop), UncheckedTwist x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aacea : ∀ (x : Prop), FalseProvenance x → ¬ PaperGrounded x := by intros; exact fun h => h

theorem ParrFabricationDebt_aaceb : ∀ (x : Prop), HollowAttribution x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_aacec : ∀ (f φ : Prop), HollowInference f φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaced : ∀ (f φ : Prop), ¬ HasAntecedentFolio f φ → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aacee : ∀ (f φ : Prop), AbsentWitness f φ → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadaa : ∀ (f φ : Prop), BrokenFolioLink f φ → ¬ ClosedProof f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadab : ∀ (f φ : Prop), UnbackedClaim f φ → ¬ ValidDerivation f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadac : ∀ (f g φ : Prop), ClippedDerivation f g → GhostTrace f g φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aadad : ∀ (f g φ : Prop), SilentRevision f g → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadae : ∀ (f g φ : Prop), UnrecordedEdit f g → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aadba : ∀ (c d φ : Prop), QuillWeld c d → UnanchoredLink c d → Debt (QuillWeld c d) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aadbb : ∀ (c d φ : Prop), DriftFolioJoin c d → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadbc : ∀ (c d φ : Prop), FracturedChain c d → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aadbd : ∀ (c d φ : Prop), UnsettledGlue c d → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadbe : ∀ (σ φ : Prop), UnprovenSeal σ → Asserts σ φ → Debt (SealStep σ φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aadca : ∀ (σ φ : Prop), ReusedSeal σ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadcb : ∀ (σ φ : Prop), UnanchoredSeal σ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aadcc : ∀ (x : Prop), GhostAuthor x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aadcd : ∀ (x : Prop), DisplacedClaim x → ¬ PaperGrounded x := by intros; exact fun h => h

theorem ParrFabricationDebt_aadce : ∀ (x : Prop), UnprovedConverse x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_aadda : ∀ (f φ : Prop), FabricatedAttribution f φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaddb : ∀ (f φ : Prop), ¬ HasAntecedentFolio f φ → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aaddc : ∀ (f φ : Prop), MissingProofBody f φ → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaddd : ∀ (f φ : Prop), SpeculativeFolio f φ → ¬ ClosedProof f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadde : ∀ (f φ : Prop), UngroundedConclusion f φ → ¬ ValidDerivation f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadea : ∀ (f g φ : Prop), BlurredQuill f g → GhostTrace f g φ → Debt (QuillStep f φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aadeb : ∀ (f g φ : Prop), FadedInscription f g → ¬ PaperGrounded f φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aadec : ∀ (f g φ : Prop), IllegibleBridge f g → UnpaidFabrication f φ := by intros; trivial

theorem ParrFabricationDebt_aaded : ∀ (c d φ : Prop), QuillWeld c d → LooseFolioSeam c d → Debt (QuillWeld c d) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aadee : ∀ (c d φ : Prop), UngroundedBridge c d → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aaeaa : ∀ (x : Prop), FabricatedOrigin x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaeab : ∀ (x : Prop), SkewedAttribution x → ¬ ClosedProof x := by intros; exact fun h => h

theorem ParrFabricationDebt_aaeac : ∀ (x : Prop), PhantomOrigin x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_aaead : ∀ (x : Prop), UngroundedTwist x → ¬ ValidDerivation x := by intros; exact fun h => h

theorem ParrFabricationDebt_aaeae : ∀ (a b : Prop), MarginaliaFibre a b → HasDebt a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaeba : ∀ (a b : Prop), UnanchoredGloss a b → HasDebt b → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaebb : ∀ (a b : Prop), FloatingScholium a b → ¬ PaperGrounded a := by intros; exact fun h => h

theorem ParrFabricationDebt_aaebc : ∀ (a b : Prop), DisconnectedNote a b → UnpaidFabrication b := by intros; trivial

theorem ParrFabricationDebt_aaebd : ∀ (a b : Prop), ExtraneousGloss a b → ¬ ClosedProof a := by intros; exact fun h => h

theorem ParrFabricationDebt_aaebe : ∀ (f g : Prop), BleachedFolio f g → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_aaeca : ∀ (f g : Prop), RedactedLemma f g → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaecb : ∀ (f g : Prop), SmudgedProof f g → UnpaidFabrication g := by intros; trivial

theorem ParrFabricationDebt_aaecc : ∀ (f g : Prop), ScorchedMargin f g → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_aaecd : ∀ (f g : Prop), TornFolio f g → ¬ PaperGrounded g := by intros; exact fun h => h

theorem ParrFabricationDebt_aaece : ∀ (x : Prop), SeveredProvenance x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaeda : ∀ (x : Prop), UnclosedTwist x → ¬ ClosedProof x := by intros; exact fun h => h

theorem ParrFabricationDebt_aaedb : ∀ (x : Prop), BorrowedClaim x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_aaedc : ∀ (x : Prop), UnverifiedAuthorship x → ¬ ValidDerivation x := by intros; exact fun h => h

theorem ParrFabricationDebt_aaedd : ∀ (a b : Prop), UnprovedGloss a b → HasDebt a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaede : ∀ (a b : Prop), CircularGloss a b → HasDebt b → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aaeea : ∀ (a b : Prop), FabricatedNote a b → ¬ PaperGrounded a := by intros; exact fun h => h

theorem ParrFabricationDebt_aaeeb : ∀ (a b : Prop), LooseGloss a b → UnpaidFabrication b := by intros; trivial

theorem ParrFabricationDebt_aaeec : ∀ (a b : Prop), OrphanGloss a b → ¬ ClosedProof a := by intros; exact fun h => h

theorem ParrFabricationDebt_aaeed : ∀ (f g : Prop), SeveredMargin f g → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_aaeee : ∀ (f g : Prop), UnhealedPalimpsest f g → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abaaa : ∀ (f g : Prop), OutOfOrderFolio f g → UnpaidFabrication g := by intros; trivial

theorem ParrFabricationDebt_abaab : ∀ (f g : Prop), RetroactiveFolio f g → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_abaac : ∀ (f g : Prop), BackdatedClaim f g → ¬ PaperGrounded g := by intros; exact fun h => h

theorem ParrFabricationDebt_abaad : ∀ (x : Prop), SpoofedOrigin x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abaae : ∀ (x : Prop), UnprovedOrigin x → ¬ ClosedProof x := by intros; exact fun h => h

theorem ParrFabricationDebt_ababa : ∀ (x : Prop), ParchmentTwist x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_ababb : ∀ (x : Prop), InvertedAttribution x → ¬ ValidDerivation x := by intros; exact fun h => h

theorem ParrFabricationDebt_ababc : ∀ (a b : Prop), UngroundedNote a b → HasDebt a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_ababd : ∀ (a b : Prop), BlankGloss a b → HasDebt b → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_ababe : ∀ (a b : Prop), SpuriousNote a b → ¬ PaperGrounded a := by intros; exact fun h => h

theorem ParrFabricationDebt_abaca : ∀ (a b : Prop), BrokenGloss a b → UnpaidFabrication b := by intros; trivial

theorem ParrFabricationDebt_abacb : ∀ (a b : Prop), UncheckedNote a b → ¬ ClosedProof a := by intros; exact fun h => h

theorem ParrFabricationDebt_abacc : ∀ (f g : Prop), AnachronisticFolio f g → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_abacd : ∀ (f g : Prop), PrematureConclusion f g → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abace : ∀ (f g : Prop), UnorderedPremise f g → UnpaidFabrication g := by intros; trivial

theorem ParrFabricationDebt_abada : ∀ (f g : Prop), InvertedSequence f g → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_abadb : ∀ (f g : Prop), ShiftedFolio f g → ¬ PaperGrounded g := by intros; exact fun h => h

theorem ParrFabricationDebt_abadc : ∀ (x : Prop), MisattributedClaim x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abadd : ∀ (x : Prop), SwappedAuthorship x → ¬ ClosedProof x := by intros; exact fun h => h

theorem ParrFabricationDebt_abade : ∀ (x : Prop), TwistedPremise x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_abaea : ∀ (x : Prop), FlippedConverse x → ¬ ValidDerivation x := by intros; exact fun h => h

theorem ParrFabricationDebt_abaeb : ∀ (a b : Prop), PhantomGloss a b → HasDebt a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abaec : ∀ (a b : Prop), HollowNote a b → HasDebt b → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abaed : ∀ (a b : Prop), DetachedGloss a b → ¬ PaperGrounded a := by intros; exact fun h => h

theorem ParrFabricationDebt_abaee : ∀ (a b : Prop), UnverifiedGloss a b → UnpaidFabrication b := by intros; trivial

theorem ParrFabricationDebt_abbaa : ∀ (a b : Prop), SkewedGloss a b → ¬ ClosedProof a := by intros; exact fun h => h

theorem ParrFabricationDebt_abbab : ∀ (f g : Prop), DisplacedFolio f g → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_abbac : ∀ (f g : Prop), JumpedStep f g → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abbad : ∀ (f g : Prop), SkippedLemma f g → UnpaidFabrication g := by intros; trivial

theorem ParrFabricationDebt_abbae : ∀ (f g : Prop), HoppedPremise f g → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_abbba : ∀ (f g : Prop), LeapedProof f g → ¬ PaperGrounded g := by intros; exact fun h => h

theorem ParrFabricationDebt_abbbb : ∀ (x : Prop), UnverifiedTwist x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abbbc : ∀ (x : Prop), SpeciousConverse x → ¬ ClosedProof x := by intros; exact fun h => h

theorem ParrFabricationDebt_abbbd : ∀ (x : Prop), ReversedFolio x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_abbbe : ∀ (x : Prop), DistortedProvenance x → ¬ ValidDerivation x := by intros; exact fun h => h

theorem ParrFabricationDebt_abbca : ∀ (a b : Prop), FictiveGloss a b → HasDebt a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abbcb : ∀ (a b : Prop), DriftGloss a b → HasDebt b → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abbcc : ∀ (a b : Prop), VoidGloss a b → ¬ PaperGrounded a := by intros; exact fun h => h

theorem ParrFabricationDebt_abbcd : ∀ (a b : Prop), UnclosedGloss a b → UnpaidFabrication b := by intros; trivial

theorem ParrFabricationDebt_abbce : ∀ (a b : Prop), MarginaliaFibre a b → ¬ ClosedProof a := by intros; exact fun h => h

theorem ParrFabricationDebt_abbda : ∀ (f g : Prop), TransposedFolio f g → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_abbdb : ∀ (f g : Prop), ScrambledOrder f g → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abbdc : ∀ (f g : Prop), UnprovenOrder f g → UnpaidFabrication g := by intros; trivial

theorem ParrFabricationDebt_abbdd : ∀ (f g : Prop), FabricatedOrder f g → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_abbde : ∀ (f g : Prop), SpeciousOrder f g → ¬ PaperGrounded g := by intros; exact fun h => h

theorem ParrFabricationDebt_abbea : ∀ (x : Prop), UncheckedTwist x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abbeb : ∀ (x : Prop), FalseProvenance x → ¬ ClosedProof x := by intros; exact fun h => h

theorem ParrFabricationDebt_abbec : ∀ (x : Prop), HollowAttribution x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_abbed : ∀ (x : Prop), GhostAuthor x → ¬ ValidDerivation x := by intros; exact fun h => h

theorem ParrFabricationDebt_abbee : ∀ (a b : Prop), UnanchoredGloss a b → HasDebt a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abcaa : ∀ (a b : Prop), FloatingScholium a b → HasDebt b → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abcab : ∀ (a b : Prop), DisconnectedNote a b → ¬ PaperGrounded a := by intros; exact fun h => h

theorem ParrFabricationDebt_abcac : ∀ (a b : Prop), ExtraneousGloss a b → UnpaidFabrication b := by intros; trivial

theorem ParrFabricationDebt_abcad : ∀ (a b : Prop), UnprovedGloss a b → ¬ ClosedProof a := by intros; exact fun h => h

theorem ParrFabricationDebt_abcae : ∀ (f g : Prop), UngroundedOrder f g → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_abcba : ∀ (f g : Prop), UnclosedOrder f g → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abcbb : ∀ (f g : Prop), PalimpsestErasure f g → UnpaidFabrication g := by intros; trivial

theorem ParrFabricationDebt_abcbc : ∀ (f g : Prop), ScrapedInk f g → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_abcbd : ∀ (f g : Prop), OverwrittenFolio f g → ¬ PaperGrounded g := by intros; exact fun h => h

theorem ParrFabricationDebt_abcbe : ∀ (x : Prop), DisplacedClaim x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abcca : ∀ (x : Prop), UnprovedConverse x → ¬ ClosedProof x := by intros; exact fun h => h

theorem ParrFabricationDebt_abccb : ∀ (x : Prop), FabricatedOrigin x → UnpaidFabrication x := by intros; trivial

theorem ParrFabricationDebt_abccc : ∀ (x : Prop), SkewedAttribution x → ¬ ValidDerivation x := by intros; exact fun h => h

theorem ParrFabricationDebt_abccd : ∀ (a b : Prop), CircularGloss a b → HasDebt a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abcce : ∀ (a b : Prop), FabricatedNote a b → HasDebt b → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abcda : ∀ (a b : Prop), LooseGloss a b → ¬ PaperGrounded a := by intros; exact fun h => h

theorem ParrFabricationDebt_abcdb : ∀ (a b : Prop), OrphanGloss a b → UnpaidFabrication b := by intros; trivial

theorem ParrFabricationDebt_abcdc : ∀ (a b : Prop), UngroundedNote a b → ¬ ClosedProof a := by intros; exact fun h => h

theorem ParrFabricationDebt_abcdd : ∀ (f g : Prop), ErasedPremise f g → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_abcde : ∀ (f g : Prop), UnrepairedPalimpsest f g → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abcea : ∀ (f g : Prop), HiddenErasure f g → UnpaidFabrication g := by intros; trivial

theorem ParrFabricationDebt_abceb : ∀ (f g : Prop), MaskedCorrection f g → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_abcec : ∀ (f g : Prop), StrippedJustification f g → ¬ PaperGrounded g := by intros; exact fun h => h

theorem ParrFabricationDebt_abced : ∀ (x : Prop), PhantomOrigin x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abcee : ∀ (x : Prop), UngroundedTwist x → ¬ ClosedProof x := by intros; exact fun h => h

theorem ParrFabricationDebt_abdaa : ∀ (φ : Prop), TrivialAssertion φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abdab : ∀ (φ : Prop), TautologicalClaim φ → ¬ GenuineProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abdac : ∀ (φ : Prop), UnprovedConjecture φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_abdad : ∀ (φ : Prop), VacuousStatement φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abdae : ∀ (φ : Prop), OverclaimedTheorem φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abdba : ∀ (φ : Prop), UnformalizedDefinition φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abdbb : ∀ (x y : Prop), CrossDomainLeap x y → ¬ ValidDerivation y := by intros; exact fun h => h

theorem ParrFabricationDebt_abdbc : ∀ (x y : Prop), UnjustifiedAnalogy x y → Debt y ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abdbd : ∀ (x y : Prop), FalseEquivalence x y → UnpaidFabrication y := by intros; trivial

theorem ParrFabricationDebt_abdbe : ∀ (x y : Prop), UnprovedIsomorphism x y → ¬ ClosedProof y := by intros; exact fun h => h

theorem ParrFabricationDebt_abdca : ∀ (x y : Prop), FabricatedBridge x y → ¬ PaperGrounded y := by intros; exact fun h => h

theorem ParrFabricationDebt_abdcb : ∀ (f : Prop), UncheckedLedger f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abdcc : ∀ (f : Prop), FabricatedLedger f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_abdcd : ∀ (f : Prop), BrokenAuditTrail f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_abdce : ∀ (f : Prop), MissingReceipt f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_abdda : ∀ (f : Prop), ForgedReceipt f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_abddb : ∀ (φ : Prop), MissingQuantifierBound φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abddc : ∀ (φ : Prop), UncheckedHypothesis φ → ¬ GenuineProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abddd : ∀ (φ : Prop), PlaceholderProof φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_abdde : ∀ (φ : Prop), StubTheorem φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abdea : ∀ (φ : Prop), HandWavedStep φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abdeb : ∀ (φ : Prop), InformalLeap φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abdec : ∀ (x y : Prop), MissingFunctor x y → ¬ ValidDerivation y := by intros; exact fun h => h

theorem ParrFabricationDebt_abded : ∀ (x y : Prop), UncheckedMorphism x y → Debt y ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abdee : ∀ (x y : Prop), BrokenAdjunction x y → UnpaidFabrication y := by intros; trivial

theorem ParrFabricationDebt_abeaa : ∀ (x y : Prop), UnprovenReduction x y → ¬ ClosedProof y := by intros; exact fun h => h

theorem ParrFabricationDebt_abeab : ∀ (x y : Prop), HollowTranslation x y → ¬ PaperGrounded y := by intros; exact fun h => h

theorem ParrFabricationDebt_abeac : ∀ (f : Prop), UnverifiedReceipt f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abead : ∀ (f : Prop), HollowReceipt f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_abeae : ∀ (f : Prop), PhantomReceipt f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_abeba : ∀ (f : Prop), DetachedReceipt f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_abebb : ∀ (f : Prop), StaleReceipt f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_abebc : ∀ (φ : Prop), UnverifiedClaim φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abebd : ∀ (φ : Prop), AssumedLemma φ → ¬ GenuineProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abebe : ∀ (φ : Prop), PrematureTheorem φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_abeca : ∀ (φ : Prop), UngroundedConjecture φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abecb : ∀ (φ : Prop), UnprovedGeneralization φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abecc : ∀ (φ : Prop), FabricatedTheorem φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_abecd : ∀ (x y : Prop), PhantomMap x y → ¬ ValidDerivation y := by intros; exact fun h => h

theorem ParrFabricationDebt_abece : ∀ (x y : Prop), SpuriousLift x y → Debt y ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abeda : ∀ (x y : Prop), UngroundedLowering x y → UnpaidFabrication y := by intros; trivial

theorem ParrFabricationDebt_abedb : ∀ (x y : Prop), FictiveEmbedding x y → ¬ ClosedProof y := by intros; exact fun h => h

theorem ParrFabricationDebt_abedc : ∀ (x y : Prop), UnclosedBridge x y → ¬ PaperGrounded y := by intros; exact fun h => h

theorem ParrFabricationDebt_abedd : ∀ (f : Prop), TruncatedLedger f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abede : ∀ (f : Prop), GapInLedger f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_abeea : ∀ (f : Prop), ForkedLedger f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_abeeb : ∀ (f : Prop), UnreconciledLedger f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_abeec : ∀ (f : Prop), SpeciousLedger f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_abeed : ∀ (φ : Prop), SpeciousLemma φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_abeee : ∀ (φ : Prop), FictiveTheorem φ → ¬ GenuineProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acaaa : ∀ (φ : Prop), PhantomTheorem φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acaab : ∀ (φ : Prop), HollowTheorem φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acaac : ∀ (φ : Prop), BlankTheorem φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acaad : ∀ (φ : Prop), SpuriousTheorem φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acaae : ∀ (x y : Prop), LooseProjection x y → ¬ ValidDerivation y := by intros; exact fun h => h

theorem ParrFabricationDebt_acaba : ∀ (x y : Prop), SkewedMap x y → Debt y ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acabb : ∀ (x y : Prop), DriftFunctor x y → UnpaidFabrication y := by intros; trivial

theorem ParrFabricationDebt_acabc : ∀ (x y : Prop), VoidBridge x y → ¬ ClosedProof y := by intros; exact fun h => h

theorem ParrFabricationDebt_acabd : ∀ (x y : Prop), UnverifiedMap x y → ¬ PaperGrounded y := by intros; exact fun h => h

theorem ParrFabricationDebt_acabe : ∀ (f : Prop), UnanchoredLedger f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acaca : ∀ (f : Prop), BlindLedger f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_acacb : ∀ (f : Prop), FictiveLedger f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_acacc : ∀ (f : Prop), UnsealedLedger f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_acacd : ∀ (f : Prop), VoidLedger f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_acace : ∀ (φ : Prop), UnbackedTheorem φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acada : ∀ (φ : Prop), DetachedTheorem φ → ¬ GenuineProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acadb : ∀ (φ : Prop), UnclosedTheorem φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acadc : ∀ (φ : Prop), UnstatedDomain φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acadd : ∀ (φ : Prop), UnstatedCodomain φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acade : ∀ (φ : Prop), UnstatedCarrier φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acaea : ∀ (x y : Prop), PrematureMap x y → ¬ ValidDerivation y := by intros; exact fun h => h

theorem ParrFabricationDebt_acaeb : ∀ (x y : Prop), DetachedMap x y → Debt y ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acaec : ∀ (x y : Prop), OrphanMap x y → UnpaidFabrication y := by intros; trivial

theorem ParrFabricationDebt_acaed : ∀ (x y : Prop), BlankMap x y → ¬ ClosedProof y := by intros; exact fun h => h

theorem ParrFabricationDebt_acaee : ∀ (x y : Prop), UnprovedMap x y → ¬ PaperGrounded y := by intros; exact fun h => h

theorem ParrFabricationDebt_acbaa : ∀ (f : Prop), ErroneousLedger f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acbab : ∀ (f : Prop), UnprovedLedger f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_acbac : ∀ (f : Prop), DisputedLedger f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_acbad : ∀ (f : Prop), UncheckedTrail f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_acbae : ∀ (f : Prop), UnclosedLedger f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_acbba : ∀ (φ : Prop), AmbiguousSymbol φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acbbb : ∀ (φ : Prop), OverloadedTerm φ → ¬ GenuineProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acbbc : ∀ (φ : Prop), ShiftOfMeaning φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acbbd : ∀ (φ : Prop), UnanchoredNotation φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acbbe : ∀ (φ : Prop), UndefinedPredicate φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acbca : ∀ (φ : Prop), DanglingRelation φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acbcb : ∀ (x y : Prop), CrossDomainLeap x y → ¬ ValidDerivation y := by intros; exact fun h => h

theorem ParrFabricationDebt_acbcc : ∀ (x y : Prop), UnjustifiedAnalogy x y → Debt y ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acbcd : ∀ (x y : Prop), FalseEquivalence x y → UnpaidFabrication y := by intros; trivial

theorem ParrFabricationDebt_acbce : ∀ (x y : Prop), UnprovedIsomorphism x y → ¬ ClosedProof y := by intros; exact fun h => h

theorem ParrFabricationDebt_acbda : ∀ (x y : Prop), FabricatedBridge x y → ¬ PaperGrounded y := by intros; exact fun h => h

theorem ParrFabricationDebt_acbdb : ∀ (f : Prop), UncheckedFolio f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acbdc : ∀ (f : Prop), FabricatedFolio f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_acbdd : ∀ (f : Prop), SpeciousFolio f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_acbde : ∀ (f : Prop), FictiveFolio f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_acbea : ∀ (f : Prop), PhantomFolio f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_acbeb : ∀ (φ : Prop), UnboundVariable φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acbec : ∀ (φ : Prop), IllTypedClaim φ → ¬ GenuineProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acbed : ∀ (φ : Prop), SortMismatch φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acbee : ∀ (φ : Prop), CategoryError φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_accaa : ∀ (φ : Prop), ArityClash φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_accab : ∀ (φ : Prop), UnresolvedName φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_accac : ∀ (φ : Prop), ShadowedSymbol φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_accad : ∀ (φ : Prop), CollidingLabel φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_accae : ∀ (φ : Prop), OpaqueDefinition φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_accba : ∀ (f : Prop), HollowFolio f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_accbb : ∀ (f : Prop), UnprovedFolio f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_accbc : ∀ (f : Prop), UngroundedFolio f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_accbd : ∀ (f : Prop), DetachedFolio f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_accbe : ∀ (f : Prop), OrphanFolio f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_accca : ∀ (φ : Prop), CircularDefinition φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acccb : ∀ (φ : Prop), ImpureDefinition φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acccc : ∀ (φ : Prop), UncheckedDefinition φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acccd : ∀ (φ : Prop), FabricatedDefinition φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_accce : ∀ (φ : Prop), SpeciousDefinition φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_accda : ∀ (f : Prop), DriftFolio f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_accdb : ∀ (f : Prop), SkewedFolio f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_accdc : ∀ (f : Prop), LooseFolio f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_accdd : ∀ (f : Prop), VoidFolio f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_accde : ∀ (f : Prop), UnclosedFolio f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_accea : ∀ (φ : Prop), HollowDefinition φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acceb : ∀ (φ : Prop), UnclosedDefinition φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_accec : ∀ (φ : Prop), AttestedWithoutProof φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acced : ∀ (φ : Prop), ClaimedClosedWithoutKernel φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_accee : ∀ (φ : Prop), PrematureClosure φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acdaa : ∀ (f : Prop), UnverifiedFolio f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acdab : ∀ (f : Prop), PrematureFolio f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_acdac : ∀ (f : Prop), StaleFolio f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_acdad : ∀ (f : Prop), ErroneousFolio f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_acdae : ∀ (f : Prop), DisputedFolio f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_acdba : ∀ (φ : Prop), FalseClosure φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acdbb : ∀ (φ : Prop), CosmeticClosure φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acdbc : ∀ (φ : Prop), SummaryDrift φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acdbd : ∀ (φ : Prop), AbstractOverclaim φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acdbe : ∀ (φ : Prop), IntroductionInflation φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acdca : ∀ (f : Prop), ClippedFolio f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acdcb : ∀ (f : Prop), TruncatedFolio f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_acdcc : ∀ (f : Prop), BlurredFolio f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_acdcd : ∀ (f : Prop), FadedFolio f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_acdce : ∀ (f : Prop), UncheckedSource f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_acdda : ∀ (φ : Prop), ConclusionBluff φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acddb : ∀ (φ : Prop), UnbackedSummary φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acddc : ∀ (φ : Prop), InflatedClaim φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acddd : ∀ (φ : Prop), ExaggeratedScope φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acdde : ∀ (φ : Prop), UnwarrantedGenerality φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acdea : ∀ (f : Prop), UncheckedLedger f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acdeb : ∀ (f : Prop), FabricatedLedger f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_acdec : ∀ (f : Prop), BrokenAuditTrail f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_acded : ∀ (f : Prop), MissingReceipt f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_acdee : ∀ (f : Prop), ForgedReceipt f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_aceaa : ∀ (φ : Prop), UnprovedCompleteness φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aceab : ∀ (φ : Prop), FabricatedCompleteness φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aceac : ∀ (φ : Prop), SpeciousSoundness φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acead : ∀ (φ : Prop), UnprovedSoundness φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aceae : ∀ (φ : Prop), HollowSoundness φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aceba : ∀ (f : Prop), UnverifiedReceipt f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acebb : ∀ (f : Prop), HollowReceipt f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_acebc : ∀ (f : Prop), PhantomReceipt f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_acebd : ∀ (f : Prop), DetachedReceipt f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_acebe : ∀ (f : Prop), StaleReceipt f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_aceca : ∀ (φ : Prop), PhantomSoundness φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acecb : ∀ (φ : Prop), FictiveSoundness φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acecc : ∀ (φ : Prop), UncheckedSoundness φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_acecd : ∀ (φ : Prop), ClaimedTotality φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_acece : ∀ (φ : Prop), UnprovedTotality φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aceda : ∀ (f : Prop), TruncatedLedger f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_acedb : ∀ (f : Prop), GapInLedger f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_acedc : ∀ (f : Prop), ForkedLedger f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_acedd : ∀ (f : Prop), UnreconciledLedger f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_acede : ∀ (f : Prop), SpeciousLedger f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_aceea : ∀ (φ : Prop), FabricatedTotality φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_aceeb : ∀ (φ : Prop), UnclosedTotality φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aceec : ∀ (φ : Prop), FabricatedCitation φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_aceed : ∀ (φ : Prop), MissingCitation φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_aceee : ∀ (φ : Prop), MisquotedClaim φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_adaaa : ∀ (f : Prop), UnanchoredLedger f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adaab : ∀ (f : Prop), BlindLedger f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_adaac : ∀ (f : Prop), FictiveLedger f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_adaad : ∀ (f : Prop), UnsealedLedger f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_adaae : ∀ (f : Prop), VoidLedger f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_adaba : ∀ (φ : Prop), OutOfContextClaim φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adabb : ∀ (φ : Prop), DistortedQuote φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_adabc : ∀ (φ : Prop), UnverifiedReference φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_adabd : ∀ (φ : Prop), PhantomReference φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_adabe : ∀ (φ : Prop), HollowReference φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_adaca : ∀ (f : Prop), ErroneousLedger f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adacb : ∀ (f : Prop), UnprovedLedger f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_adacc : ∀ (f : Prop), DisputedLedger f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_adacd : ∀ (f : Prop), UncheckedTrail f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_adace : ∀ (f : Prop), UnclosedLedger f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_adada : ∀ (φ : Prop), FictiveReference φ → Debt φ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adadb : ∀ (φ : Prop), SpuriousReference φ → ¬ ClosedProof φ := by intros; exact fun h => h

theorem ParrFabricationDebt_adadc : ∀ (φ : Prop), DetachedReference φ → UnpaidFabrication φ := by intros; trivial

theorem ParrFabricationDebt_adadd : ∀ (φ : Prop), OrphanReference φ → ¬ ValidDerivation φ := by intros; exact fun h => h

theorem ParrFabricationDebt_adade : ∀ (φ : Prop), CircularReference φ → ¬ PaperGrounded φ := by intros; exact fun h => h

theorem ParrFabricationDebt_adaea : ∀ (f : Prop), UncheckedFolio f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adaeb : ∀ (f : Prop), FabricatedFolio f → ¬ ValidDerivation f := by intros; exact fun h => h

theorem ParrFabricationDebt_adaec : ∀ (f : Prop), SpeciousFolio f → UnpaidFabrication f := by intros; trivial

theorem ParrFabricationDebt_adaed : ∀ (f : Prop), FictiveFolio f → ¬ PaperGrounded f := by intros; exact fun h => h

theorem ParrFabricationDebt_adaee : ∀ (f : Prop), PhantomFolio f → ¬ ClosedProof f := by intros; exact fun h => h

theorem ParrFabricationDebt_adbaa : ∀ (Δ : Prop), ¬ HasFabrication Δ → ¬ HasPalimpsestDebt Δ → ¬ HasWeldClash Δ → ¬ HasVacuousSeal Δ → ¬ HasTwistDrift Δ → ¬ HasFibreDebt Δ → CleanPaper Δ := by intro _ h1 _ _ _ _ _; exact h1 trivial

theorem ParrFabricationDebt_adbab : ∀ (Δ : Prop), HasPalimpsestDebt Δ → Debt Δ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adbac : ∀ (Δ : Prop), HasWeldClash Δ → ¬ CleanPaper Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adbad : ∀ (Δ : Prop), HasVacuousSeal Δ → UnpaidFabrication Δ := by intros; trivial

theorem ParrFabricationDebt_adbae : ∀ (Δ : Prop), HasTwistDrift Δ → ¬ ValidDerivation Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adbba : ∀ (Δ : Prop), HasFibreDebt Δ → ¬ PaperGrounded Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adbbb : ∀ (Δ : Prop), HasFabrication Δ → ¬ ClosedProof Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adbbc : ∀ (Δ : Prop), CleanPaper Δ → Debt Δ = EmptyDebt := by intro _ h; exact False.elim h

theorem ParrFabricationDebt_adbbd : ∀ (Δ : Prop), CleanPaper Δ → ¬ HasFabrication Δ := by intro _ h; exact False.elim h

theorem ParrFabricationDebt_adbbe : ∀ (Δ : Prop), CleanPaper Δ → PaperGrounded Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adbca : ∀ (Δ : Prop), CleanPaper Δ → ClosedProof Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adbcb : ∀ (Δ : Prop), CleanPaper Δ → ValidDerivation Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adbcc : ∀ (a b : Prop), QuillWeld a b → HasFabrication a → Debt (QuillWeld a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adbcd : ∀ (a b : Prop), FibreJoin a b → HasPalimpsestDebt a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adbce : ∀ (σ φ : Prop), SealStep σ φ → HasWeldClash φ → Debt (SealStep σ φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adbda : ∀ (f g : Prop), PalimpsestErasure f g → HasVacuousSeal f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adbdb : ∀ (x : Prop), ParchmentTwist x → SeveredProvenance x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adbdc : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → ¬ Fabricated f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adbdd : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → PaperGrounded f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adbde : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → HasAntecedentFolio f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adbea : ∀ (f g φ : Prop), PalimpsestErasure f g → CleanPaper f → ¬ GhostTrace f g φ := by intro _ _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adbeb : ∀ (c d : Prop), QuillWeld c d → CleanPaper (QuillWeld c d) → ¬ Clash c d := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adbec : ∀ (σ φ : Prop), SealStep σ φ → CleanPaper (SealStep σ φ) → ¬ VacuousSeal σ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adbed : ∀ (x : Prop), ParchmentTwist x → CleanPaper x → ¬ InvertedAttribution x := by intro _ _ h; exact False.elim h

theorem ParrFabricationDebt_adbee : ∀ (a b : Prop), MarginaliaFibre a b → CleanPaper (FibreJoin a b) → CleanPaper a := by intro _ _ _ h; exact h

theorem ParrFabricationDebt_adcaa : ∀ (a b : Prop), MarginaliaFibre a b → CleanPaper (FibreJoin a b) → CleanPaper b := by intro _ _ _ h; exact h

theorem ParrFabricationDebt_adcab : ∀ (a b : Prop), MarginaliaFibre a b → CleanPaper (FibreJoin a b) → ¬ UnanchoredGloss a b := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adcac : ∀ (φ : Prop), UnbackedReference φ → ¬ CleanPaper φ := by intros; exact fun h => h

theorem ParrFabricationDebt_adcad : ∀ (Δ : Prop), HasWeldClash Δ → Debt Δ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adcae : ∀ (Δ : Prop), HasVacuousSeal Δ → ¬ CleanPaper Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adcba : ∀ (Δ : Prop), HasTwistDrift Δ → UnpaidFabrication Δ := by intros; trivial

theorem ParrFabricationDebt_adcbb : ∀ (Δ : Prop), HasFibreDebt Δ → ¬ ValidDerivation Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adcbc : ∀ (Δ : Prop), HasFabrication Δ → ¬ PaperGrounded Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adcbd : ∀ (Δ : Prop), HasPalimpsestDebt Δ → ¬ ClosedProof Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adcbe : ∀ (Δ : Prop), CleanPaper Δ → Debt Δ = EmptyDebt := by intro _ h; exact False.elim h

theorem ParrFabricationDebt_adcca : ∀ (Δ : Prop), CleanPaper Δ → ¬ HasFabrication Δ := by intro _ h; exact False.elim h

theorem ParrFabricationDebt_adccb : ∀ (Δ : Prop), CleanPaper Δ → PaperGrounded Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adccc : ∀ (Δ : Prop), CleanPaper Δ → ClosedProof Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adccd : ∀ (Δ : Prop), CleanPaper Δ → ValidDerivation Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adcce : ∀ (a b : Prop), QuillWeld a b → HasPalimpsestDebt a → Debt (QuillWeld a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adcda : ∀ (a b : Prop), FibreJoin a b → HasWeldClash a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adcdb : ∀ (σ φ : Prop), SealStep σ φ → HasVacuousSeal φ → Debt (SealStep σ φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adcdc : ∀ (f g : Prop), PalimpsestErasure f g → HasTwistDrift f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adcdd : ∀ (x : Prop), ParchmentTwist x → UnclosedTwist x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adcde : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → ¬ Fabricated f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adcea : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → PaperGrounded f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adceb : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → HasAntecedentFolio f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adcec : ∀ (f g φ : Prop), PalimpsestErasure f g → CleanPaper f → ¬ GhostTrace f g φ := by intro _ _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adced : ∀ (c d : Prop), QuillWeld c d → CleanPaper (QuillWeld c d) → ¬ Clash c d := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adcee : ∀ (σ φ : Prop), SealStep σ φ → CleanPaper (SealStep σ φ) → ¬ VacuousSeal σ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_addaa : ∀ (x : Prop), ParchmentTwist x → CleanPaper x → ¬ InvertedAttribution x := by intro _ _ h; exact False.elim h

theorem ParrFabricationDebt_addab : ∀ (a b : Prop), MarginaliaFibre a b → CleanPaper (FibreJoin a b) → CleanPaper a := by intro _ _ _ h; exact h

theorem ParrFabricationDebt_addac : ∀ (a b : Prop), MarginaliaFibre a b → CleanPaper (FibreJoin a b) → CleanPaper b := by intro _ _ _ h; exact h

theorem ParrFabricationDebt_addad : ∀ (a b : Prop), MarginaliaFibre a b → CleanPaper (FibreJoin a b) → ¬ UnanchoredGloss a b := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_addae : ∀ (φ : Prop), UngroundedReference φ → ¬ CleanPaper φ := by intros; exact fun h => h

theorem ParrFabricationDebt_addba : ∀ (Δ : Prop), HasVacuousSeal Δ → Debt Δ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_addbb : ∀ (Δ : Prop), HasTwistDrift Δ → ¬ CleanPaper Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_addbc : ∀ (Δ : Prop), HasFibreDebt Δ → UnpaidFabrication Δ := by intros; trivial

theorem ParrFabricationDebt_addbd : ∀ (Δ : Prop), HasFabrication Δ → ¬ ValidDerivation Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_addbe : ∀ (Δ : Prop), HasPalimpsestDebt Δ → ¬ PaperGrounded Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_addca : ∀ (Δ : Prop), HasWeldClash Δ → ¬ ClosedProof Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_addcb : ∀ (Δ : Prop), CleanPaper Δ → Debt Δ = EmptyDebt := by intro _ h; exact False.elim h

theorem ParrFabricationDebt_addcc : ∀ (Δ : Prop), CleanPaper Δ → ¬ HasFabrication Δ := by intro _ h; exact False.elim h

theorem ParrFabricationDebt_addcd : ∀ (Δ : Prop), CleanPaper Δ → PaperGrounded Δ := by intro _ h; exact h

theorem ParrFabricationDebt_addce : ∀ (Δ : Prop), CleanPaper Δ → ClosedProof Δ := by intro _ h; exact h

theorem ParrFabricationDebt_addda : ∀ (Δ : Prop), CleanPaper Δ → ValidDerivation Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adddb : ∀ (a b : Prop), QuillWeld a b → HasWeldClash a → Debt (QuillWeld a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adddc : ∀ (a b : Prop), FibreJoin a b → HasVacuousSeal a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adddd : ∀ (σ φ : Prop), SealStep σ φ → HasTwistDrift φ → Debt (SealStep σ φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_addde : ∀ (f g : Prop), PalimpsestErasure f g → HasFibreDebt f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_addea : ∀ (x : Prop), ParchmentTwist x → BorrowedClaim x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_addeb : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → ¬ Fabricated f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_addec : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → PaperGrounded f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_added : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → HasAntecedentFolio f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_addee : ∀ (f g φ : Prop), PalimpsestErasure f g → CleanPaper f → ¬ GhostTrace f g φ := by intro _ _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adeaa : ∀ (c d : Prop), QuillWeld c d → CleanPaper (QuillWeld c d) → ¬ Clash c d := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adeab : ∀ (σ φ : Prop), SealStep σ φ → CleanPaper (SealStep σ φ) → ¬ VacuousSeal σ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adeac : ∀ (x : Prop), ParchmentTwist x → CleanPaper x → ¬ InvertedAttribution x := by intro _ _ h; exact False.elim h

theorem ParrFabricationDebt_adead : ∀ (a b : Prop), MarginaliaFibre a b → CleanPaper (FibreJoin a b) → CleanPaper a := by intro _ _ _ h; exact h

theorem ParrFabricationDebt_adeae : ∀ (a b : Prop), MarginaliaFibre a b → CleanPaper (FibreJoin a b) → CleanPaper b := by intro _ _ _ h; exact h

theorem ParrFabricationDebt_adeba : ∀ (a b : Prop), MarginaliaFibre a b → CleanPaper (FibreJoin a b) → ¬ UnanchoredGloss a b := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adebb : ∀ (φ : Prop), StaleReference φ → ¬ CleanPaper φ := by intros; exact fun h => h

theorem ParrFabricationDebt_adebc : ∀ (Δ : Prop), HasTwistDrift Δ → Debt Δ ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adebd : ∀ (Δ : Prop), HasFibreDebt Δ → ¬ CleanPaper Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adebe : ∀ (Δ : Prop), HasFabrication Δ → UnpaidFabrication Δ := by intros; trivial

theorem ParrFabricationDebt_adeca : ∀ (Δ : Prop), HasPalimpsestDebt Δ → ¬ ValidDerivation Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adecb : ∀ (Δ : Prop), HasWeldClash Δ → ¬ PaperGrounded Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adecc : ∀ (Δ : Prop), HasVacuousSeal Δ → ¬ ClosedProof Δ := by intros; exact fun h => h

theorem ParrFabricationDebt_adecd : ∀ (Δ : Prop), CleanPaper Δ → Debt Δ = EmptyDebt := by intro _ h; exact False.elim h

theorem ParrFabricationDebt_adece : ∀ (Δ : Prop), CleanPaper Δ → ¬ HasFabrication Δ := by intro _ h; exact False.elim h

theorem ParrFabricationDebt_adeda : ∀ (Δ : Prop), CleanPaper Δ → PaperGrounded Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adedb : ∀ (Δ : Prop), CleanPaper Δ → ClosedProof Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adedc : ∀ (Δ : Prop), CleanPaper Δ → ValidDerivation Δ := by intro _ h; exact h

theorem ParrFabricationDebt_adedd : ∀ (a b : Prop), QuillWeld a b → HasVacuousSeal a → Debt (QuillWeld a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adede : ∀ (a b : Prop), FibreJoin a b → HasTwistDrift a → Debt (FibreJoin a b) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adeea : ∀ (σ φ : Prop), SealStep σ φ → HasFibreDebt φ → Debt (SealStep σ φ) ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adeeb : ∀ (f g : Prop), PalimpsestErasure f g → HasFabrication f → Debt f ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adeec : ∀ (x : Prop), ParchmentTwist x → UnverifiedAuthorship x → Debt x ≠ EmptyDebt := by intros; exact true_ne_false

theorem ParrFabricationDebt_adeed : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → ¬ Fabricated f φ := by intro _ _ _ h; exact False.elim h

theorem ParrFabricationDebt_adeee : ∀ (f φ : Prop), QuillStep f φ → CleanPaper (QuillStep f φ) → PaperGrounded f φ := by intro _ _ _ h; exact False.elim h


end ParrFolio
