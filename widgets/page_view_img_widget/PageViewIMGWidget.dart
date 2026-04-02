// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';

class PageViewIMGWidget extends StatefulWidget {
  const PageViewIMGWidget({
    super.key,
    this.width,
    this.height,
    this.listImg,
    this.borderRadius = 20.0,
  });

  final double? width;
  final double? height;
  final List<String>? listImg;
  final double borderRadius;

  @override
  State<PageViewIMGWidget> createState() => _PageViewIMGWidgetState();
}

class _PageViewIMGWidgetState extends State<PageViewIMGWidget> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _preloadImages();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _stopAutoScroll();
    _pageController.dispose();
    super.dispose();
  }

  // Предзагрузка изображений в кеш
  void _preloadImages() {
    if (widget.listImg != null) {
      for (String imageUrl in widget.listImg!) {
        if (imageUrl.isNotEmpty) {
          precacheImage(
            CachedNetworkImageProvider(imageUrl),
            context,
          );
        }
      }
    }
  }

  void _startAutoScroll() {
    // Не запускаем автопрокрутку, если изображение всего одно
    if ((widget.listImg?.length ?? 0) <= 1) {
      return;
    }

    // Отменяем существующий таймер если он уже запущен
    _stopAutoScroll();

    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (_currentPage < (widget.listImg?.length ?? 1) - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeIn,
        );
      }
    });
  }

  void _stopAutoScroll() {
    _timer?.cancel();
    _timer = null;
  }

  void _goToPreviousPage() {
    // Не выполняем действие, если изображение всего одно
    if ((widget.listImg?.length ?? 0) <= 1) {
      return;
    }

    final previousPage =
        _currentPage > 0 ? _currentPage - 1 : (widget.listImg?.length ?? 1) - 1;

    setState(() {
      _currentPage = previousPage;
    });

    _pageController.animateToPage(
      previousPage,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeIn,
    );

    // Перезапускаем автопролистывание
    _startAutoScroll();
  }

  void _goToNextPage() {
    // Не выполняем действие, если изображение всего одно
    if ((widget.listImg?.length ?? 0) <= 1) {
      return;
    }

    final nextPage =
        _currentPage < (widget.listImg?.length ?? 1) - 1 ? _currentPage + 1 : 0;

    setState(() {
      _currentPage = nextPage;
    });

    _pageController.animateToPage(
      nextPage,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeIn,
    );

    // Перезапускаем автопролистывание
    _startAutoScroll();
  }

  @override
  Widget build(BuildContext context) {
    // Получаем количество изображений
    final imageCount = widget.listImg?.length ?? 0;

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        color: Colors.transparent,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // PageView для изображений с отключенным свайпом всегда
          PageView.builder(
            controller: _pageController,
            // Всегда отключаем возможность свайпа
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (int page) {
              setState(() {
                _currentPage = page;
              });
              // Перезапускаем таймер при любом изменении страницы
              _startAutoScroll();
            },
            itemCount: imageCount,
            itemBuilder: (context, index) {
              return Container(
                width: widget.width,
                height: widget.height,
                decoration: const BoxDecoration(
                  color: Colors.black,
                ),
                child: CachedNetworkImage(
                  imageUrl: widget.listImg?[index] ?? '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[300],
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[400],
                    child: const Icon(
                      Icons.error_outline,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                  memCacheWidth: widget.width?.toInt(),
                  memCacheHeight: widget.height?.toInt(),
                  maxWidthDiskCache: widget.width?.toInt(),
                  maxHeightDiskCache: widget.height?.toInt(),
                ),
              );
            },
          ),

          // Индикаторы страниц (точки предпросмотра) - отображаются только если больше 1 изображения
          if (imageCount > 1)
            Positioned(
              bottom: 45,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  imageCount,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            ),

          // Левая кнопка - фиксированная слева и полностью прозрачная
          if (imageCount > 1)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 100, // Фиксированная ширина кнопки
              child: GestureDetector(
                onTap: _goToPreviousPage, // Пролистывание назад
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),

          // Правая кнопка - фиксированная справа и полностью прозрачная
          if (imageCount > 1)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 100, // Фиксированная ширина кнопки
              child: GestureDetector(
                onTap: _goToNextPage, // Пролистывание вперед
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
