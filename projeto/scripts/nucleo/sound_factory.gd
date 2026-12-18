class_name SoundFactory
extends RefCounted
## Gera sons provisórios por síntese (ruído + tons), sem arquivos externos.
## São criados pelo próprio projeto (sem problema de licença). Na Fase 8 entram
## sons CC0 gravados de verdade; quem chama SoundFactory.get_sound() não muda.

const MIX_RATE := 22050
static var _cache := {}


## Retorna (e guarda em cache) o som pelo nome.
static func get_sound(sound_name: String) -> AudioStreamWAV:
	if not _cache.has(sound_name):
		_cache[sound_name] = _build(sound_name)
	return _cache[sound_name]


static func _build(sound_name: String) -> AudioStreamWAV:
	match sound_name:
		"tiro_pistola": return _gunshot(0.22, 0.05, 140.0, 0.9)
		"tiro_fuzil": return _gunshot(0.32, 0.07, 110.0, 1.0)
		"tiro_sniper": return _gunshot(0.9, 0.16, 70.0, 1.0)
		"hit": return _tone([1900.0], 0.045, 0.5)
		"hit_cabeca": return _tone([2600.0, 3400.0], 0.07, 0.55)
		"abate": return _tone([900.0, 1350.0, 1800.0], 0.16, 0.5)
		"seco": return _click(0.03, 3000.0, 0.5)          # gatilho sem bala
		"recarga_saida": return _click(0.05, 1200.0, 0.6)
		"recarga_entrada": return _click(0.07, 800.0, 0.8)
		"ferrolho": return _click(0.12, 600.0, 0.6)
		"passo": return _thud(0.08, 0.35)
		"aterrissar": return _thud(0.14, 0.7)
		"impacto": return _thud(0.06, 0.5)
	push_warning("[SoundFactory] Som desconhecido: " + sound_name)
	return _tone([440.0], 0.1, 0.3)


## Tiro: estalo de ruído branco com decaimento + "soco" grave.
static func _gunshot(length: float, tail: float, thump_hz: float, volume: float) -> AudioStreamWAV:
	var n := int(length * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(length * 1000.0)
	var lowpass := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var noise := rng.randf_range(-1.0, 1.0)
		lowpass = lerpf(lowpass, noise, 0.35)          # tira um pouco do chiado
		var crack := lowpass * exp(-t / tail)
		var thump := sin(TAU * thump_hz * t) * exp(-t / (tail * 0.8)) * 0.8
		samples[i] = (crack + thump) * volume
	return _to_wav(samples)


static func _tone(freqs: Array, length: float, volume: float) -> AudioStreamWAV:
	var n := int(length * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var seg := n / freqs.size()
	for i in n:
		var t := float(i) / MIX_RATE
		var f: float = freqs[mini(i / maxi(seg, 1), freqs.size() - 1)]
		var env := minf(1.0, float(n - i) / (MIX_RATE * 0.01))  # evita estalo no fim
		samples[i] = sin(TAU * f * t) * volume * env
	return _to_wav(samples)


static func _click(length: float, freq: float, volume: float) -> AudioStreamWAV:
	var n := int(length * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(freq)
	for i in n:
		var t := float(i) / MIX_RATE
		samples[i] = (sin(TAU * freq * t) * 0.6 + rng.randf_range(-0.4, 0.4)) * exp(-t / (length * 0.25)) * volume
	return _to_wav(samples)


static func _thud(length: float, volume: float) -> AudioStreamWAV:
	var n := int(length * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(length * 777.0)
	var lowpass := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		lowpass = lerpf(lowpass, rng.randf_range(-1.0, 1.0), 0.08)
		samples[i] = (lowpass * 3.0 + sin(TAU * 90.0 * t) * 0.5) * exp(-t / (length * 0.3)) * volume
	return _to_wav(samples)


## Converte amostras (-1..1) para WAV 16 bits mono.
static func _to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav
