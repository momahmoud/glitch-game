import wave
import math
import struct
import random
import os

def check_dir(path):
    if not os.path.exists(path):
        os.makedirs(path)

# --- Synthesis Helpers ---

def get_wave_value(t, frequency, wave_type):
    if frequency <= 0: return 0.0
    phase = t * frequency
    
    if wave_type == 'sine':
        return math.sin(2 * math.pi * phase)
    elif wave_type == 'square':
        return 1.0 if (math.sin(2 * math.pi * phase) > 0) else -1.0
    elif wave_type == 'sawtooth':
        return 2.0 * (phase - math.floor(phase + 0.5))
    elif wave_type == 'triangle':
        return 2.0 * abs(2.0 * (phase - math.floor(phase + 0.5))) - 1.0
    elif wave_type == 'noise':
        return random.uniform(-1, 1)
    return 0.0

def bit_crush(value, depth=8):
    steps = 2 ** depth
    return math.floor(value * steps) / steps

def generate_sfx(filename, duration, generator_func, volume=0.5, bit_depth=16):
    check_dir(os.path.dirname(filename))
    sample_rate = 44100
    n_frames = int(sample_rate * duration)
    
    data = []
    max_val = 0.0
    
    # First pass: Generate float values
    raw_audio = []
    for i in range(n_frames):
        t = i / sample_rate
        val = generator_func(t, duration)
        if bit_depth < 16:
            val = bit_crush(val, bit_depth)
        raw_audio.append(val)
        max_val = max(max_val, abs(val))
    
    # Normalize and Write
    for val in raw_audio:
        # Normalize if peaking, else keep relative levels roughly
        norm_val = (val / max_val) * volume if max_val > 0 else 0
        norm_val = max(-1.0, min(1.0, norm_val))
        
        packed = struct.pack('<h', int(norm_val * 32767.0))
        data.append(packed)
            
    with wave.open(filename, 'w') as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(sample_rate)
        wav_file.writeframes(b''.join(data))
    print(f"Generated {filename}")

# --- Sound Definitions ---

base_path = "assets/audio"

# 1. SHOOT: Punchy Retro Laser
# Transient click + Fast Slide
def shoot_gen(t, d):
    # Envelope: Fast decay
    env = math.exp(-15 * t)
    
    # Freq Slide: 2000 -> 200
    freq = 2000 - 1800 * (t / d)**0.3
    
    tone = get_wave_value(t, freq, 'square')
    # Add a sub-octave saw for body
    tone += 0.5 * get_wave_value(t, freq/2, 'sawtooth')
    
    # Transient click (first 10ms)
    if t < 0.01:
        tone += get_wave_value(t, 0, 'noise') * 2.0
        
    return tone * env

generate_sfx(f"{base_path}/shoot.wav", 0.2, shoot_gen, volume=0.4, bit_depth=8)


# 2. EXPLOSION: Deep Rumble + Noise Crunch
def explosion_gen(t, d):
    progress = t / d
    env = (1.0 - progress) ** 2
    
    # Low freq rumble (FM synthesis-ish: Noise modulating freq)
    rumble_freq = 60 * (1.0 - progress)
    
    # Base Noise
    noise = get_wave_value(t, 0, 'noise')
    
    # Low Sine Kick
    kick = get_wave_value(t, 100 * math.exp(-10*t), 'sine') * 2.0
    
    return (noise * 0.8 + kick) * env

generate_sfx(f"{base_path}/explosion.wav", 0.5, explosion_gen, volume=0.5, bit_depth=6) # Low bit depth for crunch


# 3. BUILD: Digital Computing Arpeggio
def build_gen(t, d):
    # Fast Arpeggio: C5 E5 G5 C6 ...
    notes = [523.25, 659.25, 783.99, 1046.50]
    note_idx = int((t * 20) % len(notes)) # 20 notes per sec speed
    freq = notes[note_idx]
    
    tone = get_wave_value(t, freq, 'square')
    env = t / d # Ramp up volume? Or constant?
    
    # Slight slide up effect on each note
    return tone

generate_sfx(f"{base_path}/build.wav", 0.4, build_gen, volume=0.3, bit_depth=12)


# 4. VICTORY: Rich Fanfare
def victory_gen(t, d):
    # Simple polyphony simulation by summing sines based on time
    # Chord C Major
    freqs = [523.25, 659.25, 783.99]
    val = 0
    
    # Arpeggiate in for 0.1s, then hold chord
    if t < 0.1: val = get_wave_value(t, freqs[0], 'square')
    elif t < 0.2: val = get_wave_value(t, freqs[0], 'square') + get_wave_value(t, freqs[1], 'square')
    else: 
        # Full chord
        for f in freqs:
            val += get_wave_value(t, f, 'square')
            val += 0.5 * get_wave_value(t, f * 0.5, 'sawtooth') # Bass
            
    # Release envelope
    if t > d - 0.2:
        val *= (d - t) / 0.2
        
    return val / 4.0

generate_sfx(f"{base_path}/victory.wav", 1.5, victory_gen, volume=0.4, bit_depth=16)


# 5. GAME OVER: Power Down
def game_over_gen(t, d):
    # Sawtooth sliding down with LFO (vibrato)
    freq_base = 400 * (1 - t/d)
    lfo = 10 * math.sin(2 * math.pi * 15 * t)
    
    val = get_wave_value(t, freq_base + lfo, 'sawtooth')
    val += 0.5 * get_wave_value(t, (freq_base + lfo)/2 + 2, 'sawtooth') # Detuned sub
    
    return val * (1 - t/d)

generate_sfx(f"{base_path}/game_over.wav", 1.0, game_over_gen, volume=0.5, bit_depth=8)
