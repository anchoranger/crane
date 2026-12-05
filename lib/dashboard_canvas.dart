import 'dart:async';
import 'package:flutter/material.dart';

class DashboardTile {
  const DashboardTile({
    required this.id,
    required this.title,
    required this.build,
    this.wide = false,
  });
  final String id;
  final String title;
  final bool wide;
  final Widget Function(double width) build;
}

/// Edits a draft; only Save passes the complete ordered layout to the owner.
class DashboardCanvas extends StatefulWidget {
  const DashboardCanvas({
    super.key,
    required this.tiles,
    this.canCustomize = true,
    required this.layout,
    required this.onSave,
    required this.headerBuilder,
    required this.status,
  });
  final bool canCustomize;
  final List<DashboardTile> tiles;
  final List<String>? layout;
  final FutureOr<void> Function(List<String>) onSave;
  final Widget Function(Widget controls) headerBuilder;
  final Widget status;

  @override
  State<DashboardCanvas> createState() => _DashboardCanvasState();
}

class _DashboardCanvasState extends State<DashboardCanvas> {
  List<String>? _draft;
  bool _saving = false;
  String? _saveError;
  bool get _editing => _draft != null;
  List<String> get _saved =>
      widget.layout ?? widget.tiles.map((tile) => tile.id).toList();
  List<String> get _visible {
    final selected = (_draft ?? _saved)
        .where((id) => widget.tiles.any((tile) => tile.id == id))
        .toSet()
        .toList();
    // Keep metrics and detail panels in separate grids, preserving order within each.
    return [
      ...selected.where((id) => !_tile(id).wide),
      ...selected.where((id) => _tile(id).wide),
    ];
  }

  DashboardTile _tile(String id) =>
      widget.tiles.firstWhere((tile) => tile.id == id);

  void _move(String source, String target) {
    if (!_editing ||
        source == target ||
        _tile(source).wide != _tile(target).wide) {
      return;
    }
    final sourceIndex = _draft!.indexOf(source);
    final targetIndex = _draft!.indexOf(target);
    if (sourceIndex < 0 || targetIndex < 0) return;
    setState(() {
      _draft!.removeAt(sourceIndex);
      _draft!.insert(targetIndex, source);
    });
  }

  Future<void> _add() async {
    final hidden = widget.tiles
        .where((tile) => !_visible.contains(tile.id))
        .toList();
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add dashboard block'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: hidden
                  .map(
                    (tile) => ListTile(
                      title: Text(tile.title),
                      trailing: const Icon(Icons.add),
                      onTap: () => Navigator.pop(context, tile.id),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (!mounted || !_editing || selected == null) return;
    setState(() {
      if (!_draft!.contains(selected)) _draft!.add(selected);
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final layout = List<String>.unmodifiable(_visible);
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await widget.onSave(layout);
      if (!mounted) return;
      setState(() {
        _draft = null;
        _saving = false;
      });
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(const SnackBar(content: Text('Dashboard layout saved.')));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError =
            'Could not save the layout. Your changes are still here; please retry.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ids = _visible;
    final controls = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (!_editing)
          OutlinedButton.icon(
            onPressed: !widget.canCustomize
                ? null
                : () => setState(() {
                    _draft = [...ids];
                    _saveError = null;
                  }),
            icon: const Icon(Icons.dashboard_customize_outlined),
            label: const Text('Customize'),
          ),
        if (_editing) ...[
          OutlinedButton.icon(
            onPressed: !_saving && ids.length < widget.tiles.length
                ? _add
                : null,
            icon: const Icon(Icons.add),
            label: const Text('Add block'),
          ),
          OutlinedButton.icon(
            onPressed: _saving
                ? null
                : () => setState(
                    () => _draft = widget.tiles.map((tile) => tile.id).toList(),
                  ),
            icon: const Icon(Icons.restore),
            label: const Text('Reset layout'),
          ),
          OutlinedButton(
            onPressed: _saving ? null : () => setState(() => _draft = null),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: Text(_saving ? 'Saving…' : 'Save layout'),
          ),
        ],
      ],
    );
    final metrics = ids.where((id) => !_tile(id).wide).toList();
    final panels = ids.where((id) => _tile(id).wide).toList();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        widget.headerBuilder(_editing ? const SizedBox.shrink() : controls),
        const SizedBox(height: 16),
        if (_editing) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFB8DAD9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.dashboard_customize_outlined,
                      color: Color(0xFF0B6E75),
                      size: 22,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Customize dashboard',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Drag blocks within each section. Hide what you do not need, or add it back anytime.',
                  style: TextStyle(color: Color(0xFF627681), fontSize: 12),
                ),
                const SizedBox(height: 14),
                controls,
                if (_saving) const LinearProgressIndicator(),
                if (_saveError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      _saveError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                const Text(
                  'Save to keep this layout next time you sign in on this device.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF627681)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        widget.status,
        const SizedBox(height: 20),
        if (ids.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.dashboard_outlined,
                  size: 36,
                  color: Color(0xFF839CA5),
                ),
                SizedBox(height: 12),
                Text(
                  'No dashboard blocks selected. Use Customize → Add block to show information.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        if (metrics.isNotEmpty) ...[
          _sectionTitle(
            'At a glance',
            'Key totals across your operations',
            metrics.length,
          ),
          IgnorePointer(ignoring: _saving, child: _grid(metrics, wide: false)),
        ],
        if (panels.isNotEmpty) ...[
          const SizedBox(height: 12),
          _sectionTitle(
            'Operational insights',
            'Recent activity and status summaries',
            panels.length,
          ),
          IgnorePointer(ignoring: _saving, child: _grid(panels, wide: true)),
        ],
      ],
    );
  }

  Widget _sectionTitle(String title, String subtitle, int count) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF183649),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: Color(0xFF71838E)),
              ),
            ],
          ),
        ),
        if (_editing)
          Text(
            '$count blocks',
            style: const TextStyle(fontSize: 11, color: Color(0xFF627681)),
          ),
      ],
    ),
  );

  Widget _grid(List<String> ids, {required bool wide}) => LayoutBuilder(
    builder: (context, constraints) {
      final available = constraints.maxWidth;
      final columns = wide
          ? (available >= 900 ? 2 : 1)
          : available >= 1120 && ids.length % 4 == 0
          ? 4
          : available >= 900
          ? 3
          : available >= 600
          ? 2
          : 1;
      return Column(
        children: [
          for (var start = 0; start < ids.length; start += columns)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: 16),
                      Expanded(
                        child: start + column < ids.length
                            ? _block(
                                ids[start + column],
                                (available - (columns - 1) * 16) / columns,
                                ids,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _block(String id, double width, List<String> group) {
    final tile = _tile(id);
    final content = tile.build(_editing ? width - 2 : width);
    if (!_editing) return SizedBox(key: ValueKey('block-$id'), child: content);
    final index = group.indexOf(id);
    return DragTarget<String>(
      key: ValueKey('target-$id'),
      onWillAcceptWithDetails: (details) =>
          details.data != id && group.contains(details.data),
      onAcceptWithDetails: (details) => _move(details.data, id),
      builder: (context, candidates, rejected) => Container(
        decoration: BoxDecoration(
          color: candidates.isNotEmpty
              ? const Color(0xFFD9F0ED)
              : const Color(0xFFF1F7F8),
          border: Border.all(
            color: candidates.isNotEmpty
                ? const Color(0xFF0B8D83)
                : const Color(0xFFC6DBDF),
          ),
          borderRadius: BorderRadius.circular(17),
          boxShadow: candidates.isEmpty
              ? null
              : [const BoxShadow(color: Color(0x220B8D83), blurRadius: 12)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 38,
              child: Row(
                children: [
                  IconButton(
                    key: ValueKey('remove-$id'),
                    tooltip: 'Hide ${tile.title}',
                    onPressed: () => setState(() => _draft!.remove(id)),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    color: const Color(0xFF6A818C),
                    visualDensity: VisualDensity.compact,
                  ),
                  Text(
                    tile.wide ? 'DETAIL PANEL' : 'METRIC',
                    style: const TextStyle(
                      fontSize: 9,
                      letterSpacing: 1,
                      color: Color(0xFF627E89),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<int>(
                    tooltip: 'Move ${tile.title}',
                    icon: const Icon(Icons.more_horiz, size: 18),
                    onSelected: (offset) => _move(id, group[index + offset]),
                    itemBuilder: (_) => [
                      if (index > 0)
                        const PopupMenuItem(
                          value: -1,
                          child: Text('Move earlier'),
                        ),
                      if (index < group.length - 1)
                        const PopupMenuItem(
                          value: 1,
                          child: Text('Move later'),
                        ),
                    ],
                  ),
                  Draggable<String>(
                    key: ValueKey('drag-$id'),
                    data: id,
                    feedback: Material(
                      elevation: 8,
                      color: const Color(0xFF123A52),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.drag_indicator,
                              color: Colors.white70,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              tile.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    childWhenDragging: const SizedBox(
                      width: 38,
                      height: 38,
                      child: Icon(
                        Icons.open_with,
                        color: Color(0xFF0B8D83),
                        size: 18,
                      ),
                    ),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: Tooltip(
                        message: 'Drag ${tile.title}',
                        child: const SizedBox(
                          width: 38,
                          height: 38,
                          child: Icon(
                            Icons.drag_indicator,
                            size: 19,
                            color: Color(0xFF527780),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: IgnorePointer(child: content)),
          ],
        ),
      ),
    );
  }
}
