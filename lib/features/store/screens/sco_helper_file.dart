// import 'dart:convert';
// import 'dart:html' as html;
// import 'package:flutter/foundation.dart';

// class SEOHelper {
//   static void updateMetaTags({
//     String? title,
//     String? description,
//     String? keywords,
//     String? ogImage,
//     String? canonicalUrl,
//   }) {
//     if (kIsWeb) {
//       // Update page title
//       if (title != null) {
//         html.document.title = title;
//       }

//       // Update meta description
//       _updateMetaTag('description', description);

//       // Update meta keywords
//       _updateMetaTag('keywords', keywords);

//       // Update Open Graph meta tags
//       _updateMetaProperty('og:title', title);
//       _updateMetaProperty('og:description', description);
//       _updateMetaProperty('og:image', ogImage);

//       // Update Twitter Card meta tags
//       _updateMetaProperty('twitter:title', title);
//       _updateMetaProperty('twitter:description', description);
//       _updateMetaProperty('twitter:image', ogImage);

//       // Update canonical URL
//       if (canonicalUrl != null) {
//         _updateCanonicalUrl(canonicalUrl);
//       }
//     }
//   }
//   // Existing updateMetaTags ya jo bhi methods hain wo rehne do

//   /// Custom meta tag add/update method

//   /// ✅ Existing function for meta tags

//   static void addCustomScriptTag(String type, String content) {
//     final script = html.ScriptElement()
//       ..type = type
//       ..text = content;
//     html.document.head!.append(script);
//   }

//   static void addCustomMetaTag(String name, String content) {
//     final meta = html.MetaElement()
//       ..name = name
//       ..content = content;

//     // Remove old meta with same name
//     // html.document.head!
//     //     .querySelectorAll('meta[name="$name"]')
//     //     .forEach((e) => e.remove());

//     html.document.head!.append(meta);
//   }

//   /// ✅ New function for JSON-LD structured data
//   static void addJsonLd(Map<String, dynamic> jsonLd) {
//     final script = html.ScriptElement()
//       ..type = 'application/ld+json'
//       ..text = const JsonEncoder.withIndent('  ').convert(jsonLd);

//     // Remove any old JSON-LD script before appending
//     html.document.head!
//         .querySelectorAll('script[type="application/ld+json"]')
//         .forEach((e) => e.remove());

//     html.document.head!.append(script);
//   }

//   // static void addCustomMetaTag(String name, String content) {
//   //   if (!kIsWeb) return; // ye sirf web app ke liye chalega

//   //   // Check agar meta tag already exist karta hai
//   //   var metaTag = html.document.querySelector('meta[name="$name"]');
//   //   if (metaTag != null) {
//   //     metaTag.setAttribute('content', content);
//   //   } else {
//   //     // Naya meta tag create karo
//   //     var newMetaTag = html.MetaElement()
//   //       ..name = name
//   //       ..content = content;
//   //     html.document.head?.append(newMetaTag);
//   //   }
//   // }

//   static void _updateMetaTag(String name, String? content) {
//     if (content == null) return;

//     var metaTag = html.document.querySelector('meta[name="$name"]');
//     if (metaTag != null) {
//       metaTag.setAttribute('content', content);
//     } else {
//       // Create new meta tag if it doesn't exist
//       var newMetaTag = html.MetaElement()
//         ..name = name
//         ..content = content;
//       html.document.head?.append(newMetaTag);
//     }
//   }

//   static void _updateMetaProperty(String property, String? content) {
//     if (content == null) return;

//     var metaTag = html.document.querySelector('meta[property="$property"]');
//     if (metaTag != null) {
//       metaTag.setAttribute('content', content);
//     } else {
//       // Create new meta tag if it doesn't exist
//       var newMetaTag = html.MetaElement()
//         ..setAttribute('property', property)
//         ..content = content;
//       html.document.head?.append(newMetaTag);
//     }
//   }

//   static void _updateCanonicalUrl(String url) {
//     var canonicalLink = html.document.querySelector('link[rel="canonical"]');
//     if (canonicalLink != null) {
//       canonicalLink.setAttribute('href', url);
//     } else {
//       // Create new canonical link if it doesn't exist
//       var newCanonicalLink = html.LinkElement()
//         ..rel = 'canonical'
//         ..href = url;
//       html.document.head?.append(newCanonicalLink);
//     }
//   }

//   // Set structured data (JSON-LD) for better SEO
//   static void setStructuredData(Map<String, dynamic> structuredData) {
//     if (!kIsWeb) return;

//     // Remove existing structured data
//     var existingScript =
//         html.document.querySelector('script[type="application/ld+json"]');
//     existingScript?.remove();

//     // Add new structured data
//     var script = html.ScriptElement()
//       ..type = 'application/ld+json'
//       ..text = structuredData.toString();
//     html.document.head?.append(script);
//   }

//   // SEO helper for store pages
//   static void updateStorePageSEO({
//     required String storeName,
//     required String storeDescription,
//     String? storeImage,
//     String? storeUrl,
//     var rating,
//     String? address,
//   }) {
//     updateMetaTags(
//       title: '$storeName - Order Online | Zapitly',
//       description: storeDescription.length > 160
//           ? '${storeDescription.substring(0, 157)}...'
//           : storeDescription,
//       keywords:
//           'delivery, $storeName, food delivery, grocery delivery, online ordering',
//       ogImage: storeImage,
//       canonicalUrl: storeUrl,
//     );

//     // Add structured data for store
//     if (rating != null && address != null) {
//       setStructuredData({
//         '@context': 'https://schema.org',
//         '@type': 'Restaurant',
//         'name': storeName,
//         'description': storeDescription,
//         'image': storeImage,
//         'address': {
//           '@type': 'PostalAddress',
//           'streetAddress': address,
//         },
//         'aggregateRating': {
//           '@type': 'AggregateRating',
//           'ratingValue': rating.toString(),
//           'ratingCount': '1'
//         }
//       });
//     }
//   }

//   // SEO helper for product pages
//   static void updateProductPageSEO({
//     required String productName,
//     required String productDescription,
//     String? productImage,
//     String? productUrl,
//     double? price,
//     String? currency,
//     double? rating,
//   }) {
//     updateMetaTags(
//       title: '$productName',
//       description: productDescription.length > 160
//           ? '${productDescription.substring(0, 157)}...'
//           : productDescription,
//       keywords: 'buy online, $productName, delivery, grocery',
//       ogImage: productImage,
//       canonicalUrl: productUrl,
//     );

//     // Add structured data for product
//     if (price != null && currency != null) {
//       setStructuredData({
//         '@context': 'https://schema.org',
//         '@type': 'Product',
//         'name': productName,
//         'description': productDescription,
//         'image': productImage,
//         'offers': {
//           '@type': 'Offer',
//           'price': price.toString(),
//           'priceCurrency': currency,
//           'availability': 'https://schema.org/InStock'
//         },
//         if (rating != null)
//           'aggregateRating': {
//             '@type': 'AggregateRating',
//             'ratingValue': rating.toString(),
//             'ratingCount': '1'
//           }
//       });
//     }
//   }

//   // SEO helper for category pages
//   static void updateCategoryPageSEO({
//     required String categoryName,
//     String? categoryDescription,
//     String? categoryImage,
//     String? categoryUrl,
//   }) {
//     updateMetaTags(
//       title: '$categoryName - Shop Online | Zapitly',
//       description: categoryDescription ??
//           'Browse $categoryName products and get them delivered to your door.',
//       keywords: '$categoryName, online shopping, delivery, grocery',
//       ogImage: categoryImage,
//       canonicalUrl: categoryUrl,
//     );
//   }
// }
