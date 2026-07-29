import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/pregnancy_memory.dart';
import '../../domain/entities/pregnancy_replay.dart';
import '../../domain/usecases/journey_usecases.dart';

class JourneyController extends ChangeNotifier {
  final JourneyAddMemoryUseCase addMemoryUseCase;
  final JourneyGetMemoriesUseCase getMemoriesUseCase;
  final JourneyGenerateReplayUseCase generateReplayUseCase;
  final JourneyGetReplaysUseCase getReplaysUseCase;
  final JourneyDeleteMemoryUseCase deleteMemoryUseCase;

  JourneyController({
    required this.addMemoryUseCase,
    required this.getMemoriesUseCase,
    required this.generateReplayUseCase,
    required this.getReplaysUseCase,
    required this.deleteMemoryUseCase,
  });

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  String? _error;
  String? get error => _error;

  List<PregnancyMemory> _memories = [];
  List<PregnancyMemory> get memories => _memories;

  List<PregnancyReplay> _replays = [];
  List<PregnancyReplay> get replays => _replays;

  StreamSubscription? _memoriesSubscription;
  StreamSubscription? _replaysSubscription;

  void loadJourney(String userId) {
    _memoriesSubscription?.cancel();
    _replaysSubscription?.cancel();

    _memoriesSubscription = getMemoriesUseCase.execute(userId).listen(
      (data) {
        _memories = data;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
    
    _replaysSubscription = getReplaysUseCase.execute(userId).listen(
      (data) {
        _replays = data;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  Future<void> addMemory({
    required int week,
    required MemoryType type,
    required String description,
    File? mediaFile,
    required String userId,
  }) async {
    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      await addMemoryUseCase.execute(
        week: week,
        type: type,
        description: description,
        mediaFile: mediaFile,
        userId: userId,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<PregnancyReplay?> createReplay({
    required String userId,
    required String language,
  }) async {
    if (_memories.isEmpty) {
      _error = "Shtoni disa kujtime për të gjeneruar historinë tuaj.";
      notifyListeners();
      return null;
    }

    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      final replay = await generateReplayUseCase.execute(
        memories: _memories,
        userId: userId,
        language: language,
      );
      return replay;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> deleteMemory(String memoryId) async {
    try {
      await deleteMemoryUseCase.execute(memoryId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _memoriesSubscription?.cancel();
    _replaysSubscription?.cancel();
    super.dispose();
  }
}
