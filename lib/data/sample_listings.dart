import '../models/property.dart';

/// Demo listings. Asking prices are set around the fair estimate (see docs/DATA_SOURCES.md):
/// l1, l4, l6, l8 are fair; l2, l7 are below market; l3, l5 are above market.
/// Replace with an API / Firestore feed later.
const kListings = <Listing>[
  Listing(id: 'l1', title: '10 Marla House', city: 'Lahore', area: 'DHA Phase 6', type: 'House', price: 57000000, bedrooms: 4, bathrooms: 3, marla: 10, seller: 'Demo Seller', phone: '+92 300 0000000', imageVariant: 0),
  Listing(id: 'l2', title: '5 Marla House', city: 'Lahore', area: 'Bahria Town', type: 'House', price: 17000000, bedrooms: 3, bathrooms: 3, marla: 5, seller: 'Demo Seller', phone: '+92 300 0000000', imageVariant: 1),
  Listing(id: 'l3', title: '1 Kanal House', city: 'Lahore', area: 'Gulberg III', type: 'House', price: 190000000, bedrooms: 5, bathrooms: 5, marla: 20, seller: 'Demo Seller', phone: '+92 300 0000000', imageVariant: 2),
  Listing(id: 'l4', title: '10 Marla House', city: 'Islamabad', area: 'F-10', type: 'House', price: 142000000, bedrooms: 4, bathrooms: 4, marla: 10, seller: 'Demo Seller', phone: '+92 300 0000000', imageVariant: 3),
  Listing(id: 'l5', title: '5 Marla House', city: 'Islamabad', area: 'Bahria Town', type: 'House', price: 24000000, bedrooms: 3, bathrooms: 3, marla: 5, seller: 'Demo Seller', phone: '+92 300 0000000', imageVariant: 1),
  Listing(id: 'l6', title: '3 Bed Flat', city: 'Karachi', area: 'Clifton', type: 'Flat', price: 47000000, bedrooms: 3, bathrooms: 3, marla: 7, seller: 'Demo Seller', phone: '+92 300 0000000', imageVariant: 2),
  Listing(id: 'l7', title: '10 Marla Plot', city: 'Islamabad', area: 'DHA Phase 2', type: 'Plot', price: 29500000, bedrooms: 0, bathrooms: 0, marla: 10, seller: 'Demo Seller', phone: '+92 300 0000000', imageVariant: 0),
  Listing(id: 'l8', title: '5 Marla House', city: 'Karachi', area: 'Gulshan-e-Iqbal', type: 'House', price: 20000000, bedrooms: 3, bathrooms: 3, marla: 5, seller: 'Demo Seller', phone: '+92 300 0000000', imageVariant: 3),
];
