import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/database.dart';
import '../../widgets/common.dart';
import 'dictation.dart';
import '../plans/plans.dart';
import '../routes/route_screen.dart';
import 'voice_service.dart';

/// Say several addresses in one recording ("12 King Street Newtown, next, 5 Smith Road Bondi"), check the list,
/// and add them as stops. Every recording is kept and can be played back.
class DictateScreen extends ConsumerStatefulWidget {
  const DictateScreen({super.key, required this.routeId});
  final String routeId;

  @override
  ConsumerState<DictateScreen> createState() => _DictateScreenState();
}

class _DictateScreenState extends ConsumerState<DictateScreen> {
  final _player = AudioPlayer();
  Timer? _tick;
  StreamSubscription<dynamic>? _amp;
  double _level = 0;
  String? _busyClip; // uploading or adding stops
  String? _playing;

  VoiceService get _voice => ref.read(voiceServiceProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_voice.uploadPending());
    _player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed && mounted) setState(() => _playing = null);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _amp?.cancel();
    unawaited(_player.dispose());
    if (_voice.isRecording) unawaited(_voice.cancel());
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    if (_voice.isRecording) {
      _tick?.cancel();
      await _amp?.cancel();
      final id = await _voice.stop(widget.routeId);
      setState(() => _level = 0);
      if (id == null) {
        if (mounted) showSnack(context, 'Too short. Hold on a little longer.');
        return;
      }
      await _upload(id);
      return;
    }
    if (!await _voice.start()) {
      if (mounted) showSnack(context, 'Allow the microphone in Android settings to dictate.');
      return;
    }
    _amp = _voice.amplitude().listen((a) => setState(() => _level = ((a.current + 50) / 50).clamp(0, 1)));
    _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (_voice.elapsed >= VoiceService.maxLength) {
        unawaited(_toggleRecord());
      } else {
        setState(() {});
      }
    });
    setState(() {});
  }

  Future<void> _upload(String id) async {
    setState(() => _busyClip = id);
    try {
      final note = await _voice.upload(id);
      if (note != null && mounted) showSnack(context, note);
    } catch (e) {
      if (mounted) showSnack(context, '${errorText(e)} The recording is saved and will be sent later.');
    } finally {
      if (mounted) setState(() => _busyClip = null);
    }
  }

  Future<void> _play(VoiceClipRow c) async {
    if (_playing == c.id) {
      await _player.stop();
      setState(() => _playing = null);
      return;
    }
    try {
      final src = _voice.source(c);
      if (src.file != null) {
        await _player.setFilePath(src.file!);
      } else {
        await _player.setUrl(src.url!, headers: src.headers);
      }
      setState(() => _playing = c.id);
      unawaited(_player.play());
    } catch (_) {
      if (mounted) showSnack(context, 'Could not play this recording. It may not be uploaded yet.');
    }
  }

  Future<void> _review(VoiceClipRow c) async {
    final added = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => _ReviewScreen(clip: c, routeId: widget.routeId)));
    if (added == true && mounted) Navigator.of(context).pop();
  }

  String _mmss(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final clips = ref.watch(routeVoiceClipsProvider(widget.routeId)).value ?? const <VoiceClipRow>[];
    final rec = _voice.isRecording;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Dictate stops')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            rec ? 'Listening… say "next" between addresses.' : 'Tap the microphone and say the addresses, with "next" between them.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: EdgeInsets.all(8 + 18 * _level),
              decoration: BoxDecoration(shape: BoxShape.circle, color: rec ? scheme.errorContainer : scheme.primaryContainer),
              child: IconButton.filled(
                iconSize: 48,
                style: IconButton.styleFrom(backgroundColor: rec ? scheme.error : scheme.primary, padding: const EdgeInsets.all(20)),
                onPressed: _busyClip != null && !rec ? null : _toggleRecord,
                icon: Icon(rec ? Icons.stop : Icons.mic),
                tooltip: rec ? 'Stop' : 'Record',
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (rec) Text(_mmss(_voice.elapsed), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          if (rec) TextButton(onPressed: () => _voice.cancel().then((_) => setState(() {})), child: const Text('Discard')),
          const SizedBox(height: 24),
          if (clips.isNotEmpty) Text('Recordings on this route', style: Theme.of(context).textTheme.titleMedium),
          for (final c in clips)
            Card(
              child: ListTile(
                leading: IconButton(
                  icon: Icon(_playing == c.id ? Icons.stop_circle_outlined : Icons.play_circle_outline),
                  onPressed: () => _play(c),
                ),
                title: Text(c.transcript.isEmpty ? _statusText(c) : c.transcript, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text('${_mmss(Duration(milliseconds: c.durationMs))} · ${c.stopsCreated ? 'stops added' : _statusText(c)}'),
                trailing: _busyClip == c.id
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                    : c.stopsCreated
                        ? null
                        : (c.transcript.isEmpty && c.status != 'done' && c.localPath != null)
                            ? IconButton(tooltip: 'Send again', icon: const Icon(Icons.refresh), onPressed: () => _upload(c.id))
                            : FilledButton.tonal(onPressed: () => _review(c), child: const Text('Review')),
              ),
            ),
        ],
      ),
    );
  }

  String _statusText(VoiceClipRow c) => switch (c.status) {
        'pending' => 'Waiting for signal to turn into text',
        'uploaded' => 'Saved. Waiting for voice-to-text',
        'failed' => 'Could not turn into text. Type the addresses',
        _ => c.transcript.isEmpty ? 'No words heard' : 'Ready',
      };
}

/// Shows the addresses heard, one per line, to fix or untick before adding them as stops.
class _ReviewScreen extends ConsumerStatefulWidget {
  const _ReviewScreen({required this.clip, required this.routeId});
  final VoiceClipRow clip;
  final String routeId;

  @override
  ConsumerState<_ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<_ReviewScreen> {
  late final List<TextEditingController> _lines;
  late final List<bool> _keep;
  int? _progress;
  int _total = 1;

  @override
  void initState() {
    super.initState();
    final parts = Dictation.split(widget.clip.transcript);
    _lines = [for (final p in parts.isEmpty ? [''] : parts) TextEditingController(text: p)];
    _keep = List.filled(_lines.length, true, growable: true);
  }

  @override
  void dispose() {
    for (final c in _lines) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _add() async {
    final voice = ref.read(voiceServiceProvider);
    final chosen = [
      for (var i = 0; i < _lines.length; i++)
        if (_keep[i] && _lines[i].text.trim().length >= 3) _lines[i].text.trim()
    ];
    if (chosen.isEmpty) {
      showSnack(context, 'Nothing to add.');
      return;
    }
    final current = (ref.read(stopsProvider(widget.routeId)).value ?? const []).length;
    if (!await ensureRoom(context, ref, current: current, adding: chosen.length)) return;
    // Keep what the driver corrected, so the recording's text matches the stops made from it.
    final heard = Dictation.split(widget.clip.transcript);
    if (heard.join('|') != chosen.join('|')) await voice.setTranscript(widget.clip.id, chosen.join('. Next. '));
    setState(() {
      _progress = 0;
      _total = chosen.length;
    });
    final (found, missing) = await voice.createStops(widget.clip.id, widget.routeId, chosen, progress: (n) {
      if (mounted) setState(() => _progress = n);
    });
    if (!mounted) return;
    showSnack(context, missing == 0 ? 'Added $found stops.' : 'Added ${found + missing} stops. $missing need their location set by hand.');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final busy = _progress != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Check the addresses')),
      body: Column(children: [
        if (busy) LinearProgressIndicator(value: _progress! / _total),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (var i = 0; i < _lines.length; i++)
                Row(children: [
                  Checkbox(value: _keep[i], onChanged: busy ? null : (v) => setState(() => _keep[i] = v ?? true)),
                  Expanded(child: TextField(controller: _lines[i], enabled: !busy, decoration: InputDecoration(hintText: 'Address ${i + 1}'))),
                ]),
              TextButton.icon(
                onPressed: busy
                    ? null
                    : () => setState(() {
                          _lines.add(TextEditingController());
                          _keep.add(true);
                        }),
                icon: const Icon(Icons.add),
                label: const Text('Add a line'),
              ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: busy ? null : _add,
              icon: const Icon(Icons.playlist_add),
              label: Text('Add ${_keep.where((k) => k).length} stops'),
            ),
          ),
        ),
      ]),
    );
  }
}
