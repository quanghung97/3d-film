import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/l10n/app_localizations.dart';

extension CalendarPurposeDisplay on MuhurtaPurpose {
  String label(AppLocalizations l10n) => switch (this) {
    MuhurtaPurpose.contract => l10n.calendarPurposeContract,
    MuhurtaPurpose.construction => l10n.calendarPurposeConstruction,
    MuhurtaPurpose.business => l10n.calendarPurposeBusiness,
    MuhurtaPurpose.property => l10n.calendarPurposeProperty,
    MuhurtaPurpose.weddings => l10n.calendarPurposeWeddings,
    MuhurtaPurpose.grandOpening => l10n.calendarPurposeGrandOpening,
    MuhurtaPurpose.longTravel => l10n.calendarPurposeLongTravel,
    MuhurtaPurpose.litigation => l10n.calendarPurposeLitigation,
    MuhurtaPurpose.medicalTreatment => l10n.calendarPurposeMedicalTreatment,
    MuhurtaPurpose.study => l10n.calendarPurposeStudy,
    MuhurtaPurpose.finance => l10n.calendarPurposeFinance,
    MuhurtaPurpose.other => l10n.calendarPurposeOther,
  };
}
