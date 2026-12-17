"""Encode the game's own 30 fps Movie Maker recording, then check video and sound."""

import sys
from pathlib import Path

import aud
import bpy
import numpy as np


def read_clip(scene, path):
    seq = scene.sequence_editor_create()
    movie = seq.strips.new_movie("North Lane", str(path), 1, 1)
    sound = seq.strips.new_sound("Game audio", str(path), 2, 1)
    assert movie.fps == 30 and abs(movie.frame_duration - sound.frame_duration) <= 1
    assert sound.sound.channels == 'STEREO' and sound.sound.samplerate == 48000
    first = movie.elements[0]
    assert (first.orig_width, first.orig_height) == (1280, 720)
    return movie.frame_duration


def inspect_audio(path, frames):
    audio = aud.Sound.file(str(path)).data()
    assert audio.shape[1] == 2 and abs(len(audio) - frames * 1600) <= 3200
    peak = float(np.max(np.abs(audio)))
    # Half-second bins. Only omit the boundaries where the bus fades in and out.
    blocks = audio[:len(audio) // 24000 * 24000].reshape((-1, 24000, 2))
    levels = np.sqrt(np.mean(blocks ** 2, axis=(1, 2)))
    gap = longest = 0
    for level in levels[4:-4]:
        gap = gap + 1 if level < .00003 else 0
        longest = max(gap, longest)
    print(f"STEREO {path.name} peak {peak:.4f} longest silence {longest * .5:.1f}s", flush=True)
    assert np.isfinite(audio).all() and .002 < peak < 1.05 and longest < 2


def encode(source, target):
    s = bpy.context.scene
    r = s.render
    r.fps, r.fps_base = 30, 1.0
    r.resolution_x, r.resolution_y, r.resolution_percentage = 1280, 720, 100
    s.frame_start = 1
    frames = read_clip(s, source)
    s.frame_end = frames
    inspect_audio(source, frames)
    s.view_settings.view_transform = 'Standard'
    s.view_settings.look = 'None'
    r.image_settings.file_format = 'FFMPEG'
    r.ffmpeg.format = 'MPEG4'
    r.ffmpeg.codec = 'H264'
    r.ffmpeg.constant_rate_factor = 'HIGH'
    r.ffmpeg.ffmpeg_preset = 'GOOD'
    r.ffmpeg.audio_codec = 'AAC'
    r.ffmpeg.audio_channels = 'STEREO'
    r.ffmpeg.audio_bitrate = 192
    r.ffmpeg.audio_mixrate = 48000
    r.filepath = str(target)
    assert 'FINISHED' in bpy.ops.render.render(animation=True)
    s.sequence_editor_clear()
    assert target.is_file() and read_clip(s, target) == frames
    inspect_audio(target, frames)
    print(f"MOVIE_OK {frames} frames {frames/30:.2f}s 1280x720 H264 AAC 48000Hz")


if __name__ == "__main__":
    source, target = (Path(name).resolve() for name in sys.argv[sys.argv.index("--") + 1:])
    assert source.is_file() and source.suffix.lower() == ".avi" and target.suffix.lower() == ".mp4"
    encode(source, target)
