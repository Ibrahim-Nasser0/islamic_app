import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../domain/entities/mosque.dart';
import 'mosque_floating_card.dart';

/// Swipeable Sanctuary bottom deck over the map allowing one-thumb browsing between mosques.
class MosqueFloatingDeck extends StatefulWidget {
  final List<Mosque> mosques;
  final Mosque selectedMosque;
  final ValueChanged<Mosque> onSelectMosque;
  final ValueChanged<Mosque> onDirections;
  final VoidCallback onClose;

  const MosqueFloatingDeck({
    super.key,
    required this.mosques,
    required this.selectedMosque,
    required this.onSelectMosque,
    required this.onDirections,
    required this.onClose,
  });

  @override
  State<MosqueFloatingDeck> createState() => _MosqueFloatingDeckState();
}

class _MosqueFloatingDeckState extends State<MosqueFloatingDeck> {
  late final PageController _pageController;
  int _currentIndex = 0;

  int _resolveIndex() {
    final idx = widget.mosques.indexWhere((m) => m.id == widget.selectedMosque.id);
    return idx < 0 ? 0 : idx;
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = _resolveIndex();
    _pageController = PageController(initialPage: _currentIndex, viewportFraction: 0.92);
  }

  @override
  void didUpdateWidget(covariant MosqueFloatingDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIdx = _resolveIndex();
    if (nextIdx != _currentIndex && _pageController.hasClients) {
      _currentIndex = nextIdx;
      final disableAnim = MediaQuery.disableAnimationsOf(context);
      if (disableAnim) {
        _pageController.jumpToPage(nextIdx);
      } else {
        _pageController.animateToPage(
          nextIdx,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mosques.isEmpty) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 218.h.clamp(212.0, 252.0),
        child: PageView.builder(
          controller: _pageController,
          itemCount: widget.mosques.length,
          onPageChanged: (index) {
            _currentIndex = index;
            widget.onSelectMosque(widget.mosques[index]);
          },
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 5.w.clamp(4.0, 8.0),
              vertical: 8.h.clamp(6.0, 10.0),
            ),
            child: MosqueFloatingCard(
              mosque: widget.mosques[index],
              isNearest: index == 0,
              indexLabel: widget.mosques.length > 1
                  ? 'mosque_swipe_hint'.tr(namedArgs: {
                      'index': '${index + 1}',
                      'total': '${widget.mosques.length}',
                    })
                  : null,
              onDirectionsPressed: () => widget.onDirections(widget.mosques[index]),
              onClose: widget.onClose,
            ),
          ),
        ),
      ),
    );
  }
}
