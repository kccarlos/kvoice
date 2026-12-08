import Foundation

/// The Cohere Transcribe 2.0 graphs kvoice packages (ADR-019 amendment
/// 2026-12-08). Both the Nano `q8/` export and the full model's `f16/`
/// export use these names; FluidAudio's `CoherePipeline.loadModels(from:)`
/// reads all three from one folder. The names are pinned here, not taken
/// from the library, so the package validator and the manifest generator
/// agree without importing FluidAudio.
public enum CohereGraph {
    /// The FastConformer encoder: a fixed `[1, 128, 3500]` log-mel window
    /// (35 s at 10 ms hop) → encoder hidden states. INT8 weights in the
    /// Nano export, FP16 in the full model's. The graph the Runtime card
    /// plans.
    public static let encoderBundle = "cohere_encoder.mlmodelc"
    /// The Transformer decoder with an external, static 256-slot KV cache
    /// (FluidAudio's `v3` decoder variant), FP16 in both exports; one step
    /// per emitted token.
    public static let decoderBundle = "cohere_decoder_cache_external_v3.mlmodelc"
    /// The SentencePiece vocabulary as a `{"<id>": "<piece>"}` dictionary.
    public static let vocabularyFile = "vocab.json"
    /// The longest audio one encoder window holds; longer recordings are
    /// split into overlapping windows by the library (`transcribeLong`).
    public static let windowSeconds: Double = 35
}
