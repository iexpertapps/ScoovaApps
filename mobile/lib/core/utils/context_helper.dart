import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Safe context access utilities to prevent "Could not find the correct Provider" errors.
/// 
/// These helpers validate that providers exist before accessing them,
/// ensuring hot-reload compatibility and preventing runtime errors.
class ContextHelper {
  ContextHelper._();

  /// Safely read a bloc from context, returning null if not available.
  /// 
  /// Fix: Validates provider exists before accessing, preventing
  /// "Could not find the correct Provider" errors.
  /// 
  /// Usage:
  /// ```dart
  /// final bloc = safeRead<DashboardBloc>(context);
  /// if (bloc != null) {
  ///   bloc.add(LoadDashboardEvent());
  /// }
  /// ```
  static T? safeRead<T>(BuildContext? context) {
    if (context == null) return null;
    
    try {
      // Check if context is still mounted
      if (!context.mounted) return null;
      
      // Try to read the provider
      return context.read<T>();
    } catch (e) {
      // Provider not found or context invalid
      debugPrint('ContextHelper.safeRead: Could not read $T: $e');
      return null;
    }
  }

  /// Safely watch a bloc from context, returning null if not available.
  /// 
  /// Fix: Validates provider exists before accessing, preventing
  /// "Could not find the correct Provider" errors.
  /// 
  /// Usage:
  /// ```dart
  /// final state = safeWatch<DashboardBloc, DashboardState>(context);
  /// if (state != null) {
  ///   // Use state
  /// }
  /// ```
  static T? safeWatch<T>(BuildContext? context) {
    if (context == null) return null;
    
    try {
      // Check if context is still mounted
      if (!context.mounted) return null;
      
      // Try to watch the provider
      return context.watch<T>();
    } catch (e) {
      // Provider not found or context invalid
      debugPrint('ContextHelper.safeWatch: Could not watch $T: $e');
      return null;
    }
  }

  /// Safely select a value from a bloc, returning null if not available.
  /// 
  /// Fix: Validates provider exists before accessing, preventing
  /// "Could not find the correct Provider" errors.
  /// 
  /// Usage:
  /// ```dart
  /// final isLoading = safeSelect<DashboardBloc, bool>(
  ///   context,
  ///   (state) => state is DashboardLoading,
  /// );
  /// ```
  static R? safeSelect<T, R>(
    BuildContext? context,
    R Function(T) selector,
  ) {
    if (context == null) return null;
    
    try {
      // Check if context is still mounted
      if (!context.mounted) return null;
      
      // Try to select from the provider
      return context.select<T, R>(selector);
    } catch (e) {
      // Provider not found or context invalid
      debugPrint('ContextHelper.safeSelect: Could not select from $T: $e');
      return null;
    }
  }

  /// Check if a provider of type T is available in the context.
  /// 
  /// Fix: Validates provider exists before attempting to access it.
  /// 
  /// Usage:
  /// ```dart
  /// if (hasProvider<DashboardBloc>(context)) {
  ///   context.read<DashboardBloc>().add(LoadDashboardEvent());
  /// }
  /// ```
  static bool hasProvider<T>(BuildContext? context) {
    if (context == null) return false;
    
    try {
      // Check if context is still mounted
      if (!context.mounted) return false;
      
      // Try to read the provider (without using it)
      context.read<T>();
      return true;
    } catch (e) {
      // Provider not found
      return false;
    }
  }

  /// Safely execute a callback with a bloc, only if the bloc is available.
  /// 
  /// Fix: Validates provider exists before executing callback,
  /// preventing "Could not find the correct Provider" errors.
  /// 
  /// Usage:
  /// ```dart
  /// safeWithBloc<DashboardBloc>(
  ///   context,
  ///   (bloc) => bloc.add(LoadDashboardEvent()),
  /// );
  /// ```
  static void safeWithBloc<T>(
    BuildContext? context,
    void Function(T bloc) callback,
  ) {
    final bloc = safeRead<T>(context);
    if (bloc != null) {
      callback(bloc);
    }
  }
}

