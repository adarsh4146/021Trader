import 'package:flutter/material.dart';

class StockInfo {
  final String symbol;
  final String companyName;
  final String sector;
  final Color badgeColor;

  const StockInfo({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.badgeColor,
  });

  String get shortInitials => symbol.length >= 2 ? symbol.substring(0, 2) : symbol;
}

class StockMetadata {
  StockMetadata._();

  static const Map<String, StockInfo> catalog = {
    'RELIANCE': StockInfo(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd.',
      sector: 'Energy',
      badgeColor: Color(0xFF3B82F6),
    ),
    'TCS': StockInfo(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      sector: 'IT',
      badgeColor: Color(0xFF6366F1),
    ),
    'INFY': StockInfo(
      symbol: 'INFY',
      companyName: 'Infosys Ltd.',
      sector: 'IT',
      badgeColor: Color(0xFF0EA5E9),
    ),
    'HDFCBANK': StockInfo(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank Ltd.',
      sector: 'Banking',
      badgeColor: Color(0xFF2563EB),
    ),
    'ICICIBANK': StockInfo(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank Ltd.',
      sector: 'Banking',
      badgeColor: Color(0xFFF97316),
    ),
    'SBIN': StockInfo(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      sector: 'Banking',
      badgeColor: Color(0xFF0284C7),
    ),
    'ITC': StockInfo(
      symbol: 'ITC',
      companyName: 'ITC Ltd.',
      sector: 'FMCG',
      badgeColor: Color(0xFF14B8A6),
    ),
    'LT': StockInfo(
      symbol: 'LT',
      companyName: 'Larsen & Toubro Ltd.',
      sector: 'Infra',
      badgeColor: Color(0xFFEAB308),
    ),
    'BHARTIARTL': StockInfo(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel Ltd.',
      sector: 'Telecom',
      badgeColor: Color(0xFFEF4444),
    ),
    'AXISBANK': StockInfo(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank Ltd.',
      sector: 'Banking',
      badgeColor: Color(0xFFEC4899),
    ),
  };

  static StockInfo get(String symbol) {
    return catalog[symbol] ??
        StockInfo(
          symbol: symbol,
          companyName: symbol,
          sector: 'Equity',
          badgeColor: const Color(0xFF64748B),
        );
  }
}
