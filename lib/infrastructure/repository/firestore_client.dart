import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ─────────────────────────────────────────────
// EXCEPTIONS
// ─────────────────────────────────────────────

class FirestoreException implements Exception {
  final String message;
  final String? code;
  final dynamic original;

  const FirestoreException({
    required this.message,
    this.code,
    this.original,
  });

  @override
  String toString() => 'FirestoreException($code): $message';
}

// ─────────────────────────────────────────────
// FIRESTORE RESPONSE WRAPPER
// ─────────────────────────────────────────────

class FirestoreResponse<T> {
  final T? data;
  final bool success;
  final String? message;
  final String? documentId;

  const FirestoreResponse({
    this.data,
    required this.success,
    this.message,
    this.documentId,
  });

  factory FirestoreResponse.success({
    T? data,
    String? message,
    String? documentId,
  }) =>
      FirestoreResponse(
        data: data,
        success: true,
        message: message,
        documentId: documentId,
      );

  factory FirestoreResponse.failure(String message) =>
      FirestoreResponse(success: false, message: message);
}

// ─────────────────────────────────────────────
// QUERY PARAMS
// ─────────────────────────────────────────────

/// Supported where-clause operators
enum WhereOperator {
  isEqualTo,
  isNotEqualTo,
  isLessThan,
  isLessThanOrEqualTo,
  isGreaterThan,
  isGreaterThanOrEqualTo,
  arrayContains,
  arrayContainsAny,
  whereIn,
  whereNotIn,
  isNull,
}

/// A single where filter
class WhereClause {
  final String field;
  final WhereOperator operator;
  final dynamic value;

  const WhereClause({
    required this.field,
    required this.operator,
    this.value,
  });

  // Convenience constructors
  const WhereClause.isEqualTo(this.field, this.value)
      : operator = WhereOperator.isEqualTo;
  const WhereClause.isNotEqualTo(this.field, this.value)
      : operator = WhereOperator.isNotEqualTo;
  const WhereClause.isGreaterThan(this.field, this.value)
      : operator = WhereOperator.isGreaterThan;
  const WhereClause.isGreaterThanOrEqualTo(this.field, this.value)
      : operator = WhereOperator.isGreaterThanOrEqualTo;
  const WhereClause.isLessThan(this.field, this.value)
      : operator = WhereOperator.isLessThan;
  const WhereClause.isLessThanOrEqualTo(this.field, this.value)
      : operator = WhereOperator.isLessThanOrEqualTo;
  const WhereClause.arrayContains(this.field, this.value)
      : operator = WhereOperator.arrayContains;
  const WhereClause.arrayContainsAny(this.field, this.value)
      : operator = WhereOperator.arrayContainsAny;
  const WhereClause.whereIn(this.field, this.value)
      : operator = WhereOperator.whereIn;
  const WhereClause.whereNotIn(this.field, this.value)
      : operator = WhereOperator.whereNotIn;
  const WhereClause.isNull(this.field)
      : operator = WhereOperator.isNull,
        value = null;
}

/// Sort direction
enum OrderDirection { asc, desc }

/// A single orderBy clause
class OrderByClause {
  final String field;
  final OrderDirection direction;

  const OrderByClause(this.field,
      {this.direction = OrderDirection.asc});
  const OrderByClause.desc(this.field)
      : direction = OrderDirection.desc;
}

/// Full query parameter object — mirrors Firestore query API
class QueryParams {
  /// Where filters (ANDed together)
  final List<WhereClause> where;

  /// OrderBy fields
  final List<OrderByClause> orderBy;

  /// Max documents to return
  final int? limit;

  /// Max documents from the end
  final int? limitToLast;

  /// Pagination: start after a document snapshot
  final DocumentSnapshot? startAfterDocument;

  /// Pagination: start after raw field values
  final List<dynamic>? startAfter;

  /// Pagination: start at a document snapshot
  final DocumentSnapshot? startAtDocument;

  /// Pagination: start at raw field values
  final List<dynamic>? startAt;

  /// Pagination: end before a document snapshot
  final DocumentSnapshot? endBeforeDocument;

  /// Pagination: end before raw field values
  final List<dynamic>? endBefore;

  /// Pagination: end at a document snapshot
  final DocumentSnapshot? endAtDocument;

  /// Pagination: end at raw field values
  final List<dynamic>? endAt;

  const QueryParams({
    this.where = const [],
    this.orderBy = const [],
    this.limit,
    this.limitToLast,
    this.startAfterDocument,
    this.startAfter,
    this.startAtDocument,
    this.startAt,
    this.endBeforeDocument,
    this.endBefore,
    this.endAtDocument,
    this.endAt,
  });
}

// ─────────────────────────────────────────────
// BATCH WRITE OPERATION
// ─────────────────────────────────────────────

enum BatchOperationType { set, update, delete, merge }

class BatchOperation {
  final String collection;
  final String? documentId;
  final Map<String, dynamic>? data;
  final BatchOperationType type;

  const BatchOperation.set(this.collection, this.data, {this.documentId})
      : type = BatchOperationType.set;

  const BatchOperation.merge(this.collection, this.data, {this.documentId})
      : type = BatchOperationType.merge;

  const BatchOperation.update(this.collection, String this.documentId, this.data)
      : type = BatchOperationType.update;

  const BatchOperation.delete(this.collection, String this.documentId)
      : type = BatchOperationType.delete,
        data = null;
}

// ─────────────────────────────────────────────
// FIREBASE CLIENT
// ─────────────────────────────────────────────

class FirebaseClient {
  static FirebaseClient? _instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth? _auth;

  // ── Singleton ────────────────────────────────

  FirebaseClient._({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  factory FirebaseClient({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) {
    _instance ??= FirebaseClient._(firestore: firestore, auth: auth);
    return _instance!;
  }

  static FirebaseClient get instance {
    assert(_instance != null, 'FirebaseClient must be initialised first.');
    return _instance!;
  }

  // ── Helpers ──────────────────────────────────

  CollectionReference<Map<String, dynamic>> _col(String path) =>
      _firestore.collection(path);

  DocumentReference<Map<String, dynamic>> _doc(String col, String id) =>
      _firestore.collection(col).doc(id);

  /// Apply QueryParams to a CollectionReference → Query
  Query<Map<String, dynamic>> _applyParams(
      Query<Map<String, dynamic>> query,
      QueryParams params,
      ) {
    // Where clauses
    for (final w in params.where) {
      query = switch (w.operator) {
        WhereOperator.isEqualTo =>
            query.where(w.field, isEqualTo: w.value),
        WhereOperator.isNotEqualTo =>
            query.where(w.field, isNotEqualTo: w.value),
        WhereOperator.isLessThan =>
            query.where(w.field, isLessThan: w.value),
        WhereOperator.isLessThanOrEqualTo =>
            query.where(w.field, isLessThanOrEqualTo: w.value),
        WhereOperator.isGreaterThan =>
            query.where(w.field, isGreaterThan: w.value),
        WhereOperator.isGreaterThanOrEqualTo =>
            query.where(w.field, isGreaterThanOrEqualTo: w.value),
        WhereOperator.arrayContains =>
            query.where(w.field, arrayContains: w.value),
        WhereOperator.arrayContainsAny =>
            query.where(w.field, arrayContainsAny: w.value as List<dynamic>),
        WhereOperator.whereIn =>
            query.where(w.field, whereIn: w.value as List<dynamic>),
        WhereOperator.whereNotIn =>
            query.where(w.field, whereNotIn: w.value as List<dynamic>),
        WhereOperator.isNull =>
            query.where(w.field, isNull: true),
      };
    }

    // Order by
    for (final o in params.orderBy) {
      query = query.orderBy(
        o.field,
        descending: o.direction == OrderDirection.desc,
      );
    }

    // Limit
    if (params.limit != null) query = query.limit(params.limit!);
    if (params.limitToLast != null) {
      query = query.limitToLast(params.limitToLast!);
    }

    // Pagination — document snapshots take priority
    if (params.startAfterDocument != null) {
      query = query.startAfterDocument(params.startAfterDocument!);
    } else if (params.startAfter != null) {
      query = query.startAfter(params.startAfter!);
    }

    if (params.startAtDocument != null) {
      query = query.startAtDocument(params.startAtDocument!);
    } else if (params.startAt != null) {
      query = query.startAt(params.startAt!);
    }

    if (params.endBeforeDocument != null) {
      query = query.endBeforeDocument(params.endBeforeDocument!);
    } else if (params.endBefore != null) {
      query = query.endBefore(params.endBefore!);
    }

    if (params.endAtDocument != null) {
      query = query.endAtDocument(params.endAtDocument!);
    } else if (params.endAt != null) {
      query = query.endAt(params.endAt!);
    }

    return query;
  }

  T _guard<T>(T Function() fn) {
    try {
      return fn();
    } on FirebaseException catch (e) {
      throw FirestoreException(
        message: e.message ?? 'Firestore error',
        code: e.code,
        original: e,
      );
    } catch (e) {
      throw FirestoreException(message: e.toString(), original: e);
    }
  }

  Future<T> _guardAsync<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } on FirebaseException catch (e) {
      throw FirestoreException(
        message: e.message ?? 'Firestore error',
        code: e.code,
        original: e,
      );
    } catch (e) {
      throw FirestoreException(message: e.toString(), original: e);
    }
  }

  // ── SERVER TIMESTAMP HELPER ──────────────────

  /// Use this when setting createdAt / updatedAt fields.
  static FieldValue get serverTimestamp => FieldValue.serverTimestamp();

  // ─────────────────────────────────────────────
  // CREATE
  // ─────────────────────────────────────────────

  /// Add a document with an auto-generated ID.
  Future<FirestoreResponse<String>> addDocument({
    required String collection,
    required Map<String, dynamic> data,
    bool addTimestamps = true,
  }) =>
      _guardAsync(() async {
        if (addTimestamps) {
          data['createdAt'] = serverTimestamp;
          data['updatedAt'] = serverTimestamp;
        }
        final ref = await _col(collection).add(data);
        return FirestoreResponse.success(
          data: ref.id,
          documentId: ref.id,
          message: 'Document created',
        );
      });

  /// Set a document with a specific ID (overwrites by default).
  Future<FirestoreResponse<void>> setDocument({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
    bool merge = false,
    bool addTimestamps = true,
  }) =>
      _guardAsync(() async {
        if (addTimestamps) {
          data['updatedAt'] = serverTimestamp;
          if (!merge) data['createdAt'] = serverTimestamp;
        }
        await _doc(collection, documentId)
            .set(data, SetOptions(merge: merge));
        return FirestoreResponse.success(
          documentId: documentId,
          message: merge ? 'Document merged' : 'Document set',
        );
      });

  // ─────────────────────────────────────────────
  // READ — single document
  // ─────────────────────────────────────────────

  /// Fetch a single document by ID.
  Future<FirestoreResponse<Map<String, dynamic>>> getDocument({
    required String collection,
    required String documentId,
    Source source = Source.serverAndCache,
  }) =>
      _guardAsync(() async {
        final snap = await _doc(collection, documentId)
            .get(GetOptions(source: source));
        if (!snap.exists || snap.data() == null) {
          return FirestoreResponse.failure('Document not found');
        }
        return FirestoreResponse.success(
          data: {'id': snap.id, ...snap.data()!},
          documentId: snap.id,
        );
      });

  /// Fetch a document from a sub-collection.
  Future<FirestoreResponse<Map<String, dynamic>>> getSubDocument({
    required String collection,
    required String documentId,
    required String subCollection,
    required String subDocumentId,
    Source source = Source.serverAndCache,
  }) =>
      _guardAsync(() async {
        final snap = await _firestore
            .collection(collection)
            .doc(documentId)
            .collection(subCollection)
            .doc(subDocumentId)
            .get(GetOptions(source: source));
        if (!snap.exists || snap.data() == null) {
          return FirestoreResponse.failure('Sub-document not found');
        }
        return FirestoreResponse.success(
          data: {'id': snap.id, ...snap.data()!},
          documentId: snap.id,
        );
      });

  // ─────────────────────────────────────────────
  // READ — collections & queries
  // ─────────────────────────────────────────────

  /// Fetch all documents in a collection (with optional query params).
  Future<FirestoreResponse<List<Map<String, dynamic>>>> getCollection({
    required String collection,
    QueryParams params = const QueryParams(),
    Source source = Source.serverAndCache,
  }) =>
      _guardAsync(() async {
        Query<Map<String, dynamic>> query = _col(collection);
        query = _applyParams(query, params);
        final snap = await query.get(GetOptions(source: source));
        final docs = snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList();
        return FirestoreResponse.success(data: docs);
      });

  /// Fetch documents from a sub-collection.
  Future<FirestoreResponse<List<Map<String, dynamic>>>> getSubCollection({
    required String collection,
    required String documentId,
    required String subCollection,
    QueryParams params = const QueryParams(),
    Source source = Source.serverAndCache,
  }) =>
      _guardAsync(() async {
        Query<Map<String, dynamic>> query = _firestore
            .collection(collection)
            .doc(documentId)
            .collection(subCollection);
        query = _applyParams(query, params);
        final snap = await query.get(GetOptions(source: source));
        final docs = snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList();
        return FirestoreResponse.success(data: docs);
      });

  /// Collection group query — queries across all sub-collections with the same name.
  Future<FirestoreResponse<List<Map<String, dynamic>>>> getCollectionGroup({
    required String collectionId,
    QueryParams params = const QueryParams(),
    Source source = Source.serverAndCache,
  }) =>
      _guardAsync(() async {
        Query<Map<String, dynamic>> query =
        _firestore.collectionGroup(collectionId);
        query = _applyParams(query, params);
        final snap = await query.get(GetOptions(source: source));
        final docs = snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList();
        return FirestoreResponse.success(data: docs);
      });

  // ─────────────────────────────────────────────
  // UPDATE
  // ─────────────────────────────────────────────

  /// Update specific fields of an existing document.
  Future<FirestoreResponse<void>> updateDocument({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
    bool addTimestamp = true,
  }) =>
      _guardAsync(() async {
        if (addTimestamp) data['updatedAt'] = serverTimestamp;
        await _doc(collection, documentId).update(data);
        return FirestoreResponse.success(
          documentId: documentId,
          message: 'Document updated',
        );
      });

  /// Atomically increment a numeric field.
  Future<FirestoreResponse<void>> incrementField({
    required String collection,
    required String documentId,
    required String field,
    num incrementBy = 1,
  }) =>
      _guardAsync(() async {
        await _doc(collection, documentId).update({
          field: FieldValue.increment(incrementBy),
          'updatedAt': serverTimestamp,
        });
        return FirestoreResponse.success(
          documentId: documentId,
          message: 'Field incremented',
        );
      });

  /// Add items to an array field (no duplicates).
  Future<FirestoreResponse<void>> arrayUnion({
    required String collection,
    required String documentId,
    required String field,
    required List<dynamic> items,
  }) =>
      _guardAsync(() async {
        await _doc(collection, documentId).update({
          field: FieldValue.arrayUnion(items),
          'updatedAt': serverTimestamp,
        });
        return FirestoreResponse.success(
          documentId: documentId,
          message: 'Array union applied',
        );
      });

  /// Remove items from an array field.
  Future<FirestoreResponse<void>> arrayRemove({
    required String collection,
    required String documentId,
    required String field,
    required List<dynamic> items,
  }) =>
      _guardAsync(() async {
        await _doc(collection, documentId).update({
          field: FieldValue.arrayRemove(items),
          'updatedAt': serverTimestamp,
        });
        return FirestoreResponse.success(
          documentId: documentId,
          message: 'Array remove applied',
        );
      });

  /// Delete a specific field from a document.
  Future<FirestoreResponse<void>> deleteField({
    required String collection,
    required String documentId,
    required String field,
  }) =>
      _guardAsync(() async {
        await _doc(collection, documentId).update({
          field: FieldValue.delete(),
          'updatedAt': serverTimestamp,
        });
        return FirestoreResponse.success(
          documentId: documentId,
          message: 'Field deleted',
        );
      });

  // ─────────────────────────────────────────────
  // DELETE
  // ─────────────────────────────────────────────

  /// Delete a document by ID.
  Future<FirestoreResponse<void>> deleteDocument({
    required String collection,
    required String documentId,
  }) =>
      _guardAsync(() async {
        await _doc(collection, documentId).delete();
        return FirestoreResponse.success(
          documentId: documentId,
          message: 'Document deleted',
        );
      });

  // ─────────────────────────────────────────────
  // BATCH WRITES
  // ─────────────────────────────────────────────

  /// Execute multiple write operations atomically (max 500 ops per batch).
  Future<FirestoreResponse<void>> batchWrite({
    required List<BatchOperation> operations,
    bool addTimestamps = true,
  }) =>
      _guardAsync(() async {
        final batch = _firestore.batch();

        for (final op in operations) {
          final ref = op.documentId != null
              ? _doc(op.collection, op.documentId!)
              : _col(op.collection).doc(); // auto ID for set/merge

          switch (op.type) {
            case BatchOperationType.set:
              final data = Map<String, dynamic>.from(op.data ?? {});
              if (addTimestamps) {
                data['createdAt'] = serverTimestamp;
                data['updatedAt'] = serverTimestamp;
              }
              batch.set(ref, data);
            case BatchOperationType.merge:
              final data = Map<String, dynamic>.from(op.data ?? {});
              if (addTimestamps) data['updatedAt'] = serverTimestamp;
              batch.set(ref, data, SetOptions(merge: true));
            case BatchOperationType.update:
              final data = Map<String, dynamic>.from(op.data ?? {});
              if (addTimestamps) data['updatedAt'] = serverTimestamp;
              batch.update(ref, data);
            case BatchOperationType.delete:
              batch.delete(ref);
          }
        }

        await batch.commit();
        return FirestoreResponse.success(message: 'Batch committed');
      });

  // ─────────────────────────────────────────────
  // TRANSACTIONS
  // ─────────────────────────────────────────────

  /// Run a Firestore transaction.
  /// The [transactionHandler] receives a [Transaction] and must return a value.
  Future<FirestoreResponse<T>> runTransaction<T>({
    required Future<T> Function(Transaction transaction) transactionHandler,
    Duration timeout = const Duration(seconds: 30),
  }) =>
      _guardAsync(() async {
        final result = await _firestore.runTransaction<T>(
          transactionHandler,
          timeout: timeout,
        );
        return FirestoreResponse.success(data: result);
      });

  // ─────────────────────────────────────────────
  // REAL-TIME STREAMS
  // ─────────────────────────────────────────────

  /// Stream a single document.
  Stream<FirestoreResponse<Map<String, dynamic>>> streamDocument({
    required String collection,
    required String documentId,
  }) =>
      _guard(() => _doc(collection, documentId)
          .snapshots()
          .map((snap) {
        if (!snap.exists || snap.data() == null) {
          return FirestoreResponse<Map<String, dynamic>>.failure(
              'Document not found');
        }
        return FirestoreResponse<Map<String, dynamic>>.success(
          data: {'id': snap.id, ...snap.data()!},
          documentId: snap.id,
        );
      })
          .handleError((e) => throw FirestoreException(
        message: e is FirebaseException
            ? (e.message ?? 'Stream error')
            : e.toString(),
        code: e is FirebaseException ? e.code : null,
        original: e,
      )));

  /// Stream a collection with optional query params.
  Stream<FirestoreResponse<List<Map<String, dynamic>>>> streamCollection({
    required String collection,
    QueryParams params = const QueryParams(),
  }) =>
      _guard(() {
        Query<Map<String, dynamic>> query = _col(collection);
        query = _applyParams(query, params);
        return query
            .snapshots()
            .map((snap) {
          final docs =
          snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
          return FirestoreResponse<List<Map<String, dynamic>>>.success(
              data: docs);
        })
            .handleError((e) => throw FirestoreException(
          message: e is FirebaseException
              ? (e.message ?? 'Stream error')
              : e.toString(),
          code: e is FirebaseException ? e.code : null,
          original: e,
        ));
      });

  /// Stream a sub-collection with optional query params.
  Stream<FirestoreResponse<List<Map<String, dynamic>>>> streamSubCollection({
    required String collection,
    required String documentId,
    required String subCollection,
    QueryParams params = const QueryParams(),
  }) =>
      _guard(() {
        Query<Map<String, dynamic>> query = _firestore
            .collection(collection)
            .doc(documentId)
            .collection(subCollection);
        query = _applyParams(query, params);
        return query
            .snapshots()
            .map((snap) {
          final docs =
          snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
          return FirestoreResponse<List<Map<String, dynamic>>>.success(
              data: docs);
        })
            .handleError((e) => throw FirestoreException(
          message: e is FirebaseException
              ? (e.message ?? 'Stream error')
              : e.toString(),
          code: e is FirebaseException ? e.code : null,
          original: e,
        ));
      });

  // ─────────────────────────────────────────────
  // DOCUMENT COUNT
  // ─────────────────────────────────────────────

  /// Count documents matching query params without fetching all data.
  Future<FirestoreResponse<int>> countDocuments({
    required String collection,
    QueryParams params = const QueryParams(),
  }) =>
      _guardAsync(() async {
        Query<Map<String, dynamic>> query = _col(collection);
        query = _applyParams(query, params);
        final snap = await query.count().get();
        return FirestoreResponse.success(data: snap.count);
      });

  // ─────────────────────────────────────────────
  // DOCUMENT EXISTENCE CHECK
  // ─────────────────────────────────────────────

  Future<bool> documentExists({
    required String collection,
    required String documentId,
  }) =>
      _guardAsync(() async {
        final snap = await _doc(collection, documentId)
            .get(const GetOptions(source: Source.server));
        return snap.exists;
      });

  // ─────────────────────────────────────────────
  // AUTH HELPERS
  // ─────────────────────────────────────────────

  /// Get the current authenticated user's UID (or null if unauthenticated).
  String? get currentUserId => _auth?.currentUser?.uid;

  /// Shorthand: get the current user's document.
  Future<FirestoreResponse<Map<String, dynamic>>> getCurrentUserDocument({
    required String usersCollection,
  }) {
    final uid = currentUserId;
    if (uid == null) {
      return Future.value(
          FirestoreResponse.failure('User not authenticated'));
    }
    return getDocument(collection: usersCollection, documentId: uid);
  }
}