import Foundation
import KvoiceDomain
import KvoiceModelManagement
import KvoiceTranscription
import XCTest
@testable import KvoiceParakeet

/// ADR-019 amendment (2026-12-08): the Cohere Transcribe 2.0 Nano and 2.0
/// variants against fake-but-verifiable packages. Nothing here loads Core
/// ML or touches the network; the real packages are exercised by the opt-in
/// `LiveParakeetModelTests` / `LiveParakeetAudioFileTests` (2026-12-08).
final class CohereVariantTests: XCTestCase {
    private var fixtures: [FakeParakeetPackage] = []

    override func tearDown() {
        fixtures.forEach { $0.remove() }
        fixtures = []
        super.tearDown()
    }

    private func fixture(_ variant: ParakeetModelVariant) throws -> FakeParakeetPackage {
        let fixture = try FakeParakeetPackage.make(variant: variant)
        fixtures.append(fixture)
        return fixture
    }

    private let variants: [ParakeetModelVariant] = [.cohereTranscribe2Nano, .cohereTranscribe2]

    func testVariantsAreResolvedFromTheManifestAndDescribeThePackage() throws {
        let nano = try fixture(.cohereTranscribe2Nano)
        XCTAssertEqual(ParakeetModelVariant(manifest: nano.package.manifest), .cohereTranscribe2Nano)
        XCTAssertEqual(nano.package.manifest.family, "cohere-transcribe-2.0-nano")
        XCTAssertEqual(nano.package.manifest.source.subdirectory, "q8")
        let full = try fixture(.cohereTranscribe2)
        XCTAssertEqual(ParakeetModelVariant(manifest: full.package.manifest), .cohereTranscribe2)
        XCTAssertEqual(full.package.manifest.family, "cohere-transcribe-2.0")
        XCTAssertEqual(full.package.manifest.source.subdirectory, "f16")

        for variant in variants {
            XCTAssertEqual(variant.requiredArtifactRoots, [
                "model/cohere_encoder.mlmodelc",
                "model/cohere_decoder_cache_external_v3.mlmodelc",
                "model/vocab.json"
            ])
            XCTAssertFalse(variant.supportsStreaming, "fixed 35 s window, no cache-aware encoder")
            XCTAssertTrue(variant.emitsPunctuation)
            XCTAssertEqual(variant.languageCodes, TranscriptionLanguage.cohereTranscribe2LanguageCodes)
        }
        XCTAssertEqual(ParakeetModelVariant.cohereTranscribe2Nano.cohereModelName, "2.0-nano")
        XCTAssertEqual(ParakeetModelVariant.cohereTranscribe2.cohereModelName, "2.0")
        XCTAssertNil(ParakeetModelVariant.tdtV3.cohereModelName)
    }

    func testTheValidatorAcceptsBothPackages() throws {
        for variant in variants {
            let fixture = try fixture(variant)
            let validator = ParakeetModelPackageValidator(trustedReleases: [fixture.anchor])
            XCTAssertEqual(try validator.validate(fixture.package), variant)
        }
    }

    func testLanguageCoverageAndHints() {
        XCTAssertEqual(
            Set(TranscriptionLanguage.cohereTranscribe2LanguageCodes),
            ["ar", "de", "el", "en", "es", "fr", "it", "ja", "ko", "nl", "pl", "pt", "vi", "zh"]
        )
        for variant in variants {
            XCTAssertEqual(variant.runtimeLanguageHint(for: "zh"), "zh")
            XCTAssertEqual(variant.runtimeLanguageHint(for: "en"), "en")
            // Outside the 14: no hint, so the model detects the language.
            XCTAssertNil(variant.runtimeLanguageHint(for: "ru"))
            XCTAssertNil(variant.runtimeLanguageHint(for: nil))
            // Detection is not reported, so a hintless transcript has none.
            XCTAssertNil(variant.reportedLanguage(forHint: nil))
            XCTAssertEqual(variant.reportedLanguage(forHint: "ja"), "ja")
        }
    }

    func testComputeUnitChoices() {
        // Every choice is allowed on both models since 0.2.1. The Nano's INT8
        // encoder was refused on GPU + CPU (the Unified precedent) until it
        // was measured there on 2026-12-08: no abort, the same text as the
        // Neural Engine, slower. All stays allowed although Core ML may put
        // the INT8 encoder on the GPU there (KNOWN_ISSUES). CPU only gave
        // correct English and Chinese, unlike Paraformer. The FP16 full
        // model takes every choice.
        for units in SpeechComputeUnits.allCases {
            XCTAssertTrue(ParakeetModelVariant.cohereTranscribe2Nano.supportsComputeUnits(units), units.rawValue)
            XCTAssertTrue(ParakeetModelVariant.cohereTranscribe2.supportsComputeUnits(units), units.rawValue)
        }
    }

    func testTheEngineReloadsTheNanoUnderGPUAndCPU() async throws {
        let fixture = try fixture(.cohereTranscribe2Nano)
        let runtime = FakeParakeetRuntime()
        let engine = ParakeetTranscriptionEngine(runtime: runtime, trustedReleases: [fixture.anchor])
        try await engine.load(fixture.package)
        try await engine.setComputeUnits(.gpuAndCPU)
        let units = await engine.currentComputeUnits
        XCTAssertEqual(units, .gpuAndCPU, "the choice is stored")
        XCTAssertEqual(runtime.batchConfigurations.map(\.computeUnits), [.neuralEngineAndCPU, .gpuAndCPU],
                       "the resident Nano is reloaded under GPU + CPU")
        let loaded = await engine.loadedModelID
        XCTAssertEqual(loaded, KvoiceFluidAudioModels.cohereTranscribe2NanoModelID, "the Nano stays resident")

        // A persisted GPU + CPU choice loads the Nano straight under it.
        let cold = ParakeetTranscriptionEngine(runtime: runtime, trustedReleases: [fixture.anchor])
        try await cold.setComputeUnits(.gpuAndCPU)
        try await cold.load(fixture.package)
        XCTAssertEqual(runtime.batchConfigurations.last?.computeUnits, .gpuAndCPU)
        let coldLoaded = await cold.loadedModelID
        XCTAssertEqual(coldLoaded, KvoiceFluidAudioModels.cohereTranscribe2NanoModelID)

        // The full 2.0 (FP16) accepts it as before.
        let full = try self.fixture(.cohereTranscribe2)
        let fullEngine = ParakeetTranscriptionEngine(runtime: runtime, trustedReleases: [full.anchor])
        try await fullEngine.setComputeUnits(.gpuAndCPU)
        try await fullEngine.load(full.package)
        XCTAssertEqual(runtime.batchConfigurations.last?.computeUnits, .gpuAndCPU)
    }

    // MARK: Remove filler words (0.2.1)

    func testTheFillerWordChoiceReachesTheRuntimePerPassWithoutAReload() async throws {
        let fixture = try fixture(.cohereTranscribe2Nano)
        let runtime = FakeParakeetRuntime()
        let engine = ParakeetTranscriptionEngine(runtime: runtime, trustedReleases: [fixture.anchor])
        try await engine.load(fixture.package)
        XCTAssertEqual(runtime.fillerWordFlags, [false], "the warm-up pass is verbatim")

        _ = try await engine.transcribe(TranscriptionRequest(jobID: JobID(), audio: makeRecording(), removeFillerWords: true)) { _ in }
        _ = try await engine.transcribe(TranscriptionRequest(jobID: JobID(), audio: makeRecording())) { _ in }
        _ = try await engine.transcribe(TranscriptionRequest(jobID: JobID(), audio: makeRecording(), removeFillerWords: true)) { _ in }

        XCTAssertEqual(runtime.fillerWordFlags, [false, true, false, true], "each pass carries its own request's choice")
        XCTAssertEqual(runtime.batchConfigurations.count, 1, "switching the mode never reloads the model")
    }

    // MARK: Capped windows (a window that hit the decode budget)

    func testCappedWindowsAreLoggedAsOneScalarWarningAndTheTextIsKept() async throws {
        let fixture = try fixture(.cohereTranscribe2Nano)
        let runtime = FakeParakeetRuntime()
        runtime.transcript = ParakeetTranscript(text: "你好", cappedWindowCount: 2)
        let diagnostics = RecordingDiagnostics()
        let engine = ParakeetTranscriptionEngine(runtime: runtime, trustedReleases: [fixture.anchor], diagnostics: diagnostics)
        try await engine.load(fixture.package)

        let result = try await engine.transcribe(TranscriptionRequest(jobID: UUID(), audio: makeRecording()), events: { _ in })

        XCTAssertEqual(result.text, "你好", "a shortened transcript is still returned")
        let capped = await diagnostics.events.filter { $0.name == .sttWindowsCapped }
        XCTAssertEqual(capped.count, 1, "the warm-up pass is never reported")
        XCTAssertEqual(capped.first?.result, .warning)
        XCTAssertEqual(capped.first?.attributes.segmentCount, 2, "the number of capped windows")
        XCTAssertEqual(capped.first?.attributes.reason?.rawValue, "decodeBudgetReached")
        XCTAssertEqual(capped.first?.attributes.site?.rawValue, "transcribe")
        XCTAssertEqual(capped.first?.attributes.modelID?.rawValue, KvoiceFluidAudioModels.cohereTranscribe2NanoModelID)
    }

    func testAnUncappedTranscriptLogsNothing() async throws {
        let fixture = try fixture(.cohereTranscribe2)
        let runtime = FakeParakeetRuntime()
        runtime.transcript = ParakeetTranscript(text: "hello")
        XCTAssertEqual(runtime.transcript.cappedWindowCount, 0, "the default for every other runtime")
        let diagnostics = RecordingDiagnostics()
        let engine = ParakeetTranscriptionEngine(runtime: runtime, trustedReleases: [fixture.anchor], diagnostics: diagnostics)
        try await engine.load(fixture.package)
        _ = try await engine.transcribe(TranscriptionRequest(jobID: UUID(), audio: makeRecording()), events: { _ in })
        let capped = await diagnostics.events.filter { $0.name == .sttWindowsCapped }
        XCTAssertTrue(capped.isEmpty)
    }

    // MARK: Working space (free-space gate)

    func testTheFullModelReservesWorkingSpaceForItsCoreMLCompileCache() throws {
        // After the full 2.0's runs on 2026-12-08 Core ML's compile cache
        // held ~3.9 GB bundles (and one of ~7.7 GB), so the flat 512 MiB
        // allowance would let the gate pass a disk that then fills.
        let nano = try XCTUnwrap(ModelManifestGeneratorConfiguration.fluidAudio(modelID: KvoiceFluidAudioModels.cohereTranscribe2NanoModelID))
        let full = try XCTUnwrap(ModelManifestGeneratorConfiguration.fluidAudio(modelID: KvoiceFluidAudioModels.cohereTranscribe2ModelID))
        XCTAssertEqual(nano.workingSpaceBytes, 536_870_912)
        XCTAssertEqual(full.workingSpaceBytes, 4_294_967_296)
        // The committed manifests carry what the generator preset says.
        let loaded = try BundledSpeechModelCatalogLoader().load()
        for configuration in [nano, full] {
            let anchor = try XCTUnwrap(loaded.anchor(for: configuration.modelID))
            XCTAssertEqual(anchor.manifest.workingSpaceBytes, configuration.workingSpaceBytes, configuration.modelID)
        }
    }

    func testTheGeneratorPresetsNameTheSameBundles() throws {
        let presets: [(ParakeetModelVariant, String, String)] = [
            (.cohereTranscribe2Nano, KvoiceFluidAudioModels.cohereTranscribe2NanoModelID, "q8"),
            (.cohereTranscribe2, KvoiceFluidAudioModels.cohereTranscribe2ModelID, "f16")
        ]
        for (variant, modelID, subdirectory) in presets {
            let configuration = try XCTUnwrap(ModelManifestGeneratorConfiguration.fluidAudio(modelID: modelID))
            XCTAssertEqual(
                Set(configuration.modelRoles.keys),
                Set(variant.requiredArtifactRoots.map { String($0.dropFirst("model/".count)) })
            )
            XCTAssertEqual(configuration.modelRoles[CohereGraph.encoderBundle], .audioEncoder)
            XCTAssertEqual(configuration.modelRoles[CohereGraph.decoderBundle], .textDecoder)
            XCTAssertEqual(configuration.modelRoles[CohereGraph.vocabularyFile], .tokenizer)
            XCTAssertEqual(configuration.source.subdirectory, subdirectory)
            XCTAssertEqual(configuration.tokenizer.relativeRoot, "model")
        }
    }
}
