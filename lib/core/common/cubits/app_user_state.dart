import 'package:flutter/material.dart';

@immutable
sealed class AppUserState {}

final class AppUserInitial extends AppUserState {}
