import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/banquet_request.dart';
import '../../models/request_feed_item.dart';
import '../../models/request_type.dart';
import '../../models/retail_request.dart';
import '../../models/travel_request.dart';
import '../../providers/banquet_request_provider.dart' show RequestProvider;
import '../../theme/app_colors.dart';

class RequestHistoryScreen extends StatelessWidget {
  const RequestHistoryScreen({super.key});

  static const routeName = '/request-history';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RequestProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'History',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<RequestProvider>().loadRequests(),
          child: _HistoryBody(provider: provider),
        ),
      ),
    );
  }
}

class _HistoryBody extends StatelessWidget {
  _HistoryBody({required this.provider});

  final RequestProvider provider;
  final DateFormat _dateFormat = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading) {
      return ListView(
        padding: const EdgeInsets.only(top: 160),
        children: const [
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (provider.errorMessage != null) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 120),
        children: [
          Center(child: Text(provider.errorMessage!)),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => context.read<RequestProvider>().loadRequests(),
              child: const Text('Retry'),
            ),
          ),
        ],
      );
    }

    if (provider.requests.isEmpty) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 120),
        children: const [
          Center(child: Text('You have not submitted any requests yet.')),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final item = provider.requests[index];
        return _RequestCard(
          item: item,
          dateFormat: _dateFormat,
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: provider.requests.length,
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.item, required this.dateFormat});

  final RequestFeedItem item;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    switch (item.type) {
      case RequestType.banquet:
        return _BanquetCard(request: item.banquet!, dateFormat: dateFormat);
      case RequestType.travel:
        return _TravelCard(request: item.travel!, dateFormat: dateFormat);
      case RequestType.retail:
        return _RetailCard(request: item.retail!, dateFormat: dateFormat);
    }
  }
}

class _BanquetCard extends StatelessWidget {
  const _BanquetCard({required this.request, required this.dateFormat});

  final BanquetRequest request;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final dates = request.eventDates.map(dateFormat.format).join(', ');
    return _HistoryContainer(
      title: request.eventType.name,
      badgeLabel: 'Banquet & Venue',
      details: [
        '${request.city}, ${request.state}, ${request.country}',
        'Dates: $dates',
        'Guests: ${request.adults} adults, ${request.children} children',
        'Cuisines: ${request.cuisines.map((c) => c.name).join(', ')}',
        'Budget: ${request.budgetCurrency} ${request.budgetAmount.toStringAsFixed(0)}',
      ],
      status: request.status,
    );
  }
}

class _TravelCard extends StatelessWidget {
  const _TravelCard({required this.request, required this.dateFormat});

  final TravelRequest request;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    return _HistoryContainer(
      title: request.purpose.name,
      badgeLabel: 'Travel & Stay',
      details: [
        '${request.destinationCity}, ${request.destinationCountry}',
        'Stay: ${dateFormat.format(request.checkIn)} - ${dateFormat.format(request.checkOut)}',
        'Guests: ${request.adults} adults, ${request.children} children',
        'Rooms: ${request.roomsNeeded}, Accommodation: ${request.accommodationType.name}',
        'Budget: ${request.budgetCurrency} ${request.budgetAmount.toStringAsFixed(0)}',
      ],
      status: request.status,
    );
  }
}

class _RetailCard extends StatelessWidget {
  const _RetailCard({required this.request, required this.dateFormat});

  final RetailRequest request;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    return _HistoryContainer(
      title: request.storeType.name,
      badgeLabel: 'Retail & Shop',
      details: [
        '${request.preferredCity}, ${request.preferredCountry}',
        'Opening: ${request.openingTimeline}',
        'Categories: ${request.productCategories.map((c) => c.name).join(', ')}',
        'Floor Area: ${request.floorArea.toStringAsFixed(0)} sq.ft',
        'Budget: ${request.budgetCurrency} ${request.budgetAmount.toStringAsFixed(0)}',
      ],
      status: request.status,
    );
  }
}

class _HistoryContainer extends StatelessWidget {
  const _HistoryContainer({
    required this.title,
    required this.badgeLabel,
    required this.details,
    required this.status,
  });

  final String title;
  final String badgeLabel;
  final List<String> details;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeLabel,
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...details.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  line,
                  style: const TextStyle(color: Color(0xFF2A3243), fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _statusColor(status).withOpacity(0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: _statusColor(status),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF2E7D32);
      case 'in_progress':
        return const Color(0xFFFFA000);
      default:
        return AppColors.primary;
    }
  }
}

