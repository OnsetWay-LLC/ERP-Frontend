import 'package:equatable/equatable.dart';
import 'package:erp_system/features/activation/data/activation_repository.dart';

abstract class ActivationState extends Equatable {
  const ActivationState();
  @override List<Object?> get props => [];
}

class ActivationInitial            extends ActivationState { const ActivationInitial(); }
class ActivationLoading            extends ActivationState { const ActivationLoading(); }

class ActivationRequestsLoaded extends ActivationState {
  final List<LicenseRequest> requests;
  final Map<String, dynamic> meta;
  const ActivationRequestsLoaded(this.requests, this.meta);
  @override List<Object?> get props => [requests.length];
}

class ActivationLicensesLoaded extends ActivationState {
  final List<LicenseModel>   licenses;
  final Map<String, dynamic> meta;
  const ActivationLicensesLoaded(this.licenses, this.meta);
  @override List<Object?> get props => [licenses.length];
}

class ActivationTokenGenerated extends ActivationState {
  final LicenseToken token;
  const ActivationTokenGenerated(this.token);
  @override List<Object?> get props => [token.licenseId];
}

class ActivationRenewalGenerated extends ActivationState {
  final RenewalToken token;
  const ActivationRenewalGenerated(this.token);
  @override List<Object?> get props => [token.licenseId];
}

class ActivationTokenSent extends ActivationState {
  final SendTokenResult result;
  const ActivationTokenSent(this.result);
  @override List<Object?> get props => [result.licenseId];
}

class ActivationTokenVerified extends ActivationState {
  final VerifyTokenResult result;
  const ActivationTokenVerified(this.result);
  @override List<Object?> get props => [result.licenseId];
}

class ActivationSuccess extends ActivationState {
  final String message;
  const ActivationSuccess(this.message);
  @override List<Object?> get props => [message];
}

class ActivationError extends ActivationState {
  final String message;
  const ActivationError(this.message);
  @override List<Object?> get props => [message];
}