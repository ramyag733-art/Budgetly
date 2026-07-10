import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';

import 'package:budgetly/features/transactions/domain/usecases/add_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/update_transaction.dart';
import 'package:budgetly/features/transactions/presentation/providers/transactions_providers.dart';
import 'transaction_form_state.dart';

class TransactionFormViewModel extends StateNotifier<TransactionFormState> {
  final Ref _ref;
  final AddTransaction _addTransaction;
  final UpdateTransaction _updateTransaction;
  final Transaction? _existingTransaction;
  final Uuid _uuid = const Uuid();

  TransactionFormViewModel({
    required Ref ref,
    required AddTransaction addTransaction,
    required UpdateTransaction updateTransaction,
    Transaction? existingTransaction,
  }) : _ref = ref,
       _addTransaction = addTransaction,
       _updateTransaction = updateTransaction,
       _existingTransaction = existingTransaction,
       super(
         existingTransaction == null
             ? TransactionFormState.initial()
             : TransactionFormState(
                 amountInput: existingTransaction.amount.toString(),
                 type: existingTransaction.type,
                 categoryId: existingTransaction.categoryId,
                 notes: existingTransaction.notes,
                 transactionDate: existingTransaction.transactionDate,
                 isSaving: false,
                 errorMessage: null,
                 success: false,
               ),
       );

  void updateAmount(String input) {
    state = state.copyWith(amountInput: input);
  }

  void updateType(String type) {
    state = state.copyWith(type: type);
  }

  void updateCategory(String? categoryId) {
    state = state.copyWith(categoryId: categoryId);
  }

  void updateNotes(String? notes) {
    state = state.copyWith(notes: notes);
  }

  void updateDate(DateTime date) {
    state = state.copyWith(transactionDate: date);
  }

  Future<void> save() async {
    state = state.copyWith(isSaving: true, errorMessage: null, success: false);

    final double? parsedAmount = double.tryParse(state.amountInput);
    if (parsedAmount == null || parsedAmount <= 0) {
      state = state.copyWith(
        errorMessage: 'Please enter a valid amount greater than zero.',
        isSaving: false,
      );
      return;
    }

    if (state.categoryId == null || state.categoryId!.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please select a category.',
        isSaving: false,
      );
      return;
    }

    final authState = _ref.read(authStateProvider);
    final String? userId = authState.when(
      loading: () => null,
      authenticated: (user) => user.uid,
      unauthenticated: () => null,
      error: (_, __) => null,
    );

    if (userId == null) {
      state = state.copyWith(
        errorMessage: 'User is not authenticated.',
        isSaving: false,
      );
      return;
    }

    final now = DateTime.now();

    if (_existingTransaction != null) {
      final updatedTx = _existingTransaction.copyWith(
        amount: parsedAmount,
        type: state.type,
        categoryId: state.categoryId,
        notes: state.notes,
        transactionDate: state.transactionDate,
        updatedAt: now,
        pendingSync: true,
      );

      final result = await _updateTransaction(updatedTx);
      result.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message,
            isSaving: false,
          );
        },
        (_) {
          state = state.copyWith(isSaving: false, success: true);
        },
      );
    } else {
      final newTx = Transaction(
        id: _uuid.v4(),
        amount: parsedAmount,
        type: state.type,
        categoryId: state.categoryId,
        accountId: userId,
        notes: state.notes,
        transactionDate: state.transactionDate,
        createdAt: now,
        updatedAt: now,
        isDeleted: false,
        pendingSync: true,
      );

      final result = await _addTransaction(newTx);
      result.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message,
            isSaving: false,
          );
        },
        (_) {
          state = state.copyWith(isSaving: false, success: true);
        },
      );
    }
  }
}

final transactionFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<TransactionFormViewModel, TransactionFormState, Transaction?>((
      ref,
      existingTransaction,
    ) {
      return TransactionFormViewModel(
        ref: ref,
        addTransaction: ref.watch(addTransactionProvider),
        updateTransaction: ref.watch(updateTransactionProvider),
        existingTransaction: existingTransaction,
      );
    });
