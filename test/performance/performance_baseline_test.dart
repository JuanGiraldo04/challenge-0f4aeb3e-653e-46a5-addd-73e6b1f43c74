import 'package:flutter_test/flutter_test.dart';
import 'package:retail_app/core/utils/performance_monitor.dart';
import 'package:retail_app/core/constants/app_constants.dart';
import 'package:retail_app/domain/entities/product.dart';
import 'performance_test_utils.dart';

void main() {
  group('Performance Baseline Tests', () {
    late PerformanceMonitor performanceMonitor;

    setUp(() {
      performanceMonitor = PerformanceMonitor();
    });

    // El monitor es un singleton: este test debe seguir siendo el primero.
    test('Initial performance monitoring state should be inactive', () {
      expect(performanceMonitor.performanceHistory.isEmpty, true);
    });

    testWidgets('Start monitoring should begin sampling performance',
        (tester) async {
      final before = performanceMonitor.performanceHistory.length;
      performanceMonitor.startMonitoring();
      await captureDebugPrintAsync(() =>
          tester.pump(PerformanceConstants.performanceSamplingInterval * 2));
      performanceMonitor.stopMonitoring();
      expect(performanceMonitor.performanceHistory.length, greaterThan(before));
    });

    test('Network latency over the threshold should be reported', () {
      final over = PerformanceConstants.maxNetworkLatency.inMilliseconds + 1;
      final logs = captureDebugPrint(() {
        performanceMonitor.recordNetworkLatency(Duration(milliseconds: over));
      });
      expect(logs, hasLength(1));
      expect(logs.single, contains('${over}ms'));
    });

    test('Network latency within the threshold should not be reported', () {
      final logs = captureDebugPrint(() {
        performanceMonitor
            .recordNetworkLatency(PerformanceConstants.maxNetworkLatency);
      });
      expect(logs, isEmpty);
    });

    test('Image load time recording should log url and duration', () {
      const testImageUrl = 'https://example.com/product.jpg';
      final logs = captureDebugPrint(() {
        performanceMonitor.recordImageLoadTime(
            testImageUrl, const Duration(milliseconds: 120));
      });
      expect(logs, hasLength(1));
      expect(logs.single, contains(testImageUrl));
      expect(logs.single, contains('120ms'));
    });

    test('Widget build time over the frame budget should be reported', () {
      final logs = captureDebugPrint(() {
        performanceMonitor.recordWidgetBuildTime(
            'ProductListScreen', const Duration(milliseconds: 45));
      });
      expect(logs, hasLength(1));
      expect(logs.single, contains('ProductListScreen'));
    });

    test('Widget build time within the frame budget should not be reported',
        () {
      final logs = captureDebugPrint(() {
        performanceMonitor.recordWidgetBuildTime(
            'ProductListScreen', const Duration(milliseconds: 8));
      });
      expect(logs, isEmpty);
    });

    test('CPU usage should be within acceptable range', () {
      final sample = PerformanceSample(
        timestamp: DateTime.now(),
        cpuUsage: 0.455,
        memoryUsageMB: 120,
        frameBuildTime: const Duration(milliseconds: 16),
      );
      expect(sample.cpuUsage <= PerformanceConstants.maxCpuUsage, true);
    });

    test('Memory usage should not exceed threshold', () {
      final sample = PerformanceSample(
        timestamp: DateTime.now(),
        cpuUsage: 0.3,
        memoryUsageMB: 85,
        frameBuildTime: const Duration(milliseconds: 14),
      );
      expect(
          sample.memoryUsageMB <= PerformanceConstants.maxMemoryUsageMB, true);
    });

    test('Frame build time should meet 60fps target', () {
      final sample = PerformanceSample(
        timestamp: DateTime.now(),
        cpuUsage: 0.25,
        memoryUsageMB: 90,
        frameBuildTime: const Duration(milliseconds: 12),
      );
      expect(sample.frameBuildTime <= PerformanceConstants.maxFrameBuildTime,
          true);
    });

    test('Performance sample should serialize to JSON correctly', () {
      final sample = PerformanceSample(
        timestamp: DateTime.now(),
        cpuUsage: 0.35,
        memoryUsageMB: 100,
        frameBuildTime: const Duration(milliseconds: 15),
      );
      final json = sample.toJson();
      expect(json.containsKey('timestamp'), true);
      expect(json.containsKey('cpuUsage'), true);
      expect(json.containsKey('memoryUsageMB'), true);
      expect(json['frameBuildTimeMs'], 15);
    });

    test('Performance constants should have valid values', () {
      expect(PerformanceConstants.maxMemoryUsageMB > 0, true);
      expect(PerformanceConstants.maxCpuUsage > 0, true);
      expect(PerformanceConstants.maxFrameBuildTime.inMilliseconds > 0, true);
      expect(PerformanceConstants.networkTimeout.inMilliseconds > 0, true);
    });

    test('Warning thresholds should be lower than max thresholds', () {
      expect(
          PerformanceConstants.warningCpuUsage <
              PerformanceConstants.maxCpuUsage,
          true);
      expect(
          PerformanceConstants.warningMemoryUsageMB <
              PerformanceConstants.maxMemoryUsageMB,
          true);
      expect(
          PerformanceConstants.warningFrameBuildTime <
              PerformanceConstants.maxFrameBuildTime,
          true);
    });

    testWidgets('Performance monitoring should support start and stop cycle',
        (tester) async {
      final interval = PerformanceConstants.performanceSamplingInterval * 2;
      final before = performanceMonitor.performanceHistory.length;

      performanceMonitor.startMonitoring();
      expect(performanceMonitor.performanceHistory.length, before);

      await captureDebugPrintAsync(() => tester.pump(interval));
      performanceMonitor.stopMonitoring();
      final afterStop = performanceMonitor.performanceHistory.length;
      expect(afterStop, greaterThan(before));

      await tester.pump(interval);
      expect(performanceMonitor.performanceHistory.length, afterStop);
    });

    test('Only latencies over the threshold should be reported', () {
      final limit = PerformanceConstants.maxNetworkLatency.inMilliseconds;
      final latencies = [
        limit - 100,
        limit + 100,
        limit - 1,
        limit + 400,
        limit
      ];
      final logs = captureDebugPrint(() {
        for (final ms in latencies) {
          performanceMonitor.recordNetworkLatency(Duration(milliseconds: ms));
        }
      });
      expect(logs, hasLength(2));
    });

    test('Product entity should have performance-friendly implementation', () {
      final product = Product(
        id: '1',
        name: 'Test Product',
        description: 'Test Description',
        price: 99.99,
        imageUrl: 'https://example.com/image.jpg',
        stock: 10,
        rating: 4.5,
        category: 'electronics',
      );
      expect(product.isInStock, true);
      expect(product.isPopular, true);
      expect(product.hasDiscount, false);
    });

    test('Product comparison by popularity should work correctly', () {
      final product1 = Product(
        id: '1',
        name: 'Popular Product',
        description: 'Popular',
        price: 50.0,
        imageUrl: 'https://example.com/1.jpg',
        stock: 100,
        rating: 4.8,
        category: 'electronics',
      );
      final product2 = Product(
        id: '2',
        name: 'Less Popular',
        description: 'Not popular',
        price: 30.0,
        imageUrl: 'https://example.com/2.jpg',
        stock: 50,
        rating: 3.5,
        category: 'electronics',
      );
      expect(product1.compareByPopularity(product2) < 0, true);
    });

    test('Product comparison by price should work correctly', () {
      final cheapProduct = Product(
        id: '1',
        name: 'Cheap',
        description: 'Cheap',
        price: 25.0,
        imageUrl: 'https://example.com/1.jpg',
        stock: 20,
        rating: 4.0,
        category: 'books',
      );
      final expensiveProduct = Product(
        id: '2',
        name: 'Expensive',
        description: 'Expensive',
        price: 150.0,
        imageUrl: 'https://example.com/2.jpg',
        stock: 5,
        rating: 4.5,
        category: 'electronics',
      );
      expect(cheapProduct.compareByPrice(expensiveProduct) < 0, true);
    });

    test('Performance history should be exposed as an unmodifiable list', () {
      final sample = PerformanceSample(
        timestamp: DateTime.now(),
        cpuUsage: 0.2,
        memoryUsageMB: 80,
        frameBuildTime: const Duration(milliseconds: 10),
      );
      expect(() => performanceMonitor.performanceHistory.add(sample),
          throwsUnsupportedError);
    });

    test('Cache duration constant should be reasonable', () {
      expect(PerformanceConstants.cacheDurationInDays >= 1, true);
      expect(PerformanceConstants.cacheDurationInDays <= 30, true);
    });

    test('Max cache items should support reasonable cache size', () {
      expect(PerformanceConstants.maxCacheItems > 0, true);
      expect(PerformanceConstants.maxCacheItems <= 1000, true);
    });

    test('Image cache dimensions should be set correctly', () {
      expect(PerformanceConstants.minImageCacheWidth > 0, true);
      expect(PerformanceConstants.minImageCacheHeight > 0, true);
    });

    test('ListView cache extent should allow smooth scrolling', () {
      expect(PerformanceConstants.listViewCacheExtent >= 0, true);
    });

    test('Network timeout should be adequate for operations', () {
      expect(PerformanceConstants.networkTimeout.inSeconds >= 10, true);
      expect(PerformanceConstants.networkTimeout.inSeconds <= 60, true);
    });

    test('Performance monitoring should handle rapid calls', () {
      final over = PerformanceConstants.maxNetworkLatency.inMilliseconds + 1;
      performanceMonitor.startMonitoring();
      final logs = captureDebugPrint(() {
        for (int i = 0; i < 50; i++) {
          performanceMonitor.recordNetworkLatency(Duration(milliseconds: over));
        }
      });
      performanceMonitor.stopMonitoring();
      expect(logs, hasLength(50));
    });
  });
}
