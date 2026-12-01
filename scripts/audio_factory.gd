extends RefCounted

const SAMPLE_RATE := 22050

static func make_shot() -> AudioStreamWAV:
	return _make_tone(0.22, 95.0, 0.18, true)

static func make_reload() -> AudioStreamWAV:
	return _make_tone(0.12, 420.0, 0.05, false)

static func _make_tone(duration: float, frequency: float, volume: float, noisy: bool) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var envelope := exp(-t * (18.0 if noisy else 11.0))
		var tone := sin(TAU * (frequency * t - (26.0 * t * t if noisy else 0.0)))
		var noise := randf_range(-1.0, 1.0) * (0.7 if noisy else 0.12)
		var sample := clampf((tone * 0.35 + noise) * envelope * volume, -1.0, 1.0)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream
