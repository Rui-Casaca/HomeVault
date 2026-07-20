// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonAdd => 'Adicionar';

  @override
  String get commonRemove => 'Remover';

  @override
  String get commonYes => 'Sim';

  @override
  String get commonNo => 'Não';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDone => 'Concluído';

  @override
  String get commonError => 'Erro';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get commonLoading => 'A carregar…';

  @override
  String get commonNever => 'nunca';

  @override
  String get commonOn => 'Ativado';

  @override
  String get commonOff => 'Desativado';

  @override
  String get commonConfirm => 'Confirmar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonNext => 'Seguinte';

  @override
  String get commonSkip => 'Ignorar';

  @override
  String get commonSearch => 'Pesquisar';

  @override
  String get commonShare => 'Partilhar';

  @override
  String get commonOpen => 'Abrir';

  @override
  String get commonRename => 'Mudar o nome';

  @override
  String get commonRefresh => 'Atualizar';

  @override
  String get commonNotConfigured => 'Não configurado';

  @override
  String get commonStored => 'Guardada';

  @override
  String get commonNone => 'Nenhum';

  @override
  String get navDashboard => 'Painel';

  @override
  String get navHomes => 'Casas';

  @override
  String get navSearch => 'Pesquisar';

  @override
  String get navSettings => 'Definições';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsThemeSystem => 'Predefinição do sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Predefinição do sistema';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguagePortuguese => 'Português (Portugal)';

  @override
  String get settingsCurrency => 'Moeda';

  @override
  String get settingsCurrencySubtitle =>
      'Usada nos valores dos artigos, totais do painel e exportações';

  @override
  String get settingsCurrencySelectTitle => 'Selecionar moeda';

  @override
  String get settingsSectionData => 'Dados';

  @override
  String get settingsManageCategories => 'Gerir categorias';

  @override
  String get settingsDatabase => 'Base de dados';

  @override
  String get settingsDatabaseLocal => 'SQLite local (Drift)';

  @override
  String settingsDatabaseTables(int count) {
    return 'SQLite local · $count tabelas';
  }

  @override
  String get settingsExportExcel => 'Exportar para Excel';

  @override
  String get settingsExportExcelSubtitle =>
      'Exportar uma casa para um ficheiro .xlsx formatado';

  @override
  String get settingsScanQr => 'Ler código QR';

  @override
  String get settingsScanQrSubtitle =>
      'Abrir um artigo ou divisão a partir do código QR';

  @override
  String get settingsSectionBackupSync => 'Cópias de segurança e sincronização';

  @override
  String get settingsBackupRestore => 'Cópia de segurança e restauro';

  @override
  String get settingsBackupRestoreSubtitle =>
      'Cópias encriptadas, restauro e sincronização';

  @override
  String get settingsAutomaticBackups => 'Cópias automáticas';

  @override
  String get settingsAutomaticBackupsSubtitle =>
      'Cópias encriptadas em segundo plano e armazenamento da chave';

  @override
  String get settingsDriveSync => 'Sincronização Google Drive';

  @override
  String get settingsDriveSyncSubtitle =>
      'Ligar o Drive para carregar/restaurar cópias';

  @override
  String get settingsSectionSecurity => 'Segurança';

  @override
  String get settingsSecurity => 'Segurança';

  @override
  String get settingsSecuritySubtitle =>
      'Bloqueio da app, PIN e desbloqueio biométrico';

  @override
  String get settingsSectionAppStatus => 'Estado da aplicação';

  @override
  String get settingsAppVersion => 'Versão da aplicação';

  @override
  String get settingsDatabaseSchema => 'Esquema da base de dados';

  @override
  String settingsSchemaVersion(Object version) {
    return 'Versão $version';
  }

  @override
  String get settingsBackupFormat => 'Formato da cópia';

  @override
  String settingsBackupFormatVersion(Object version) {
    return 'Versão $version';
  }

  @override
  String get settingsSectionHelpAbout => 'Ajuda e sobre';

  @override
  String get settingsAbout => 'Sobre o HomeVault';

  @override
  String get settingsAboutSubtitle =>
      'Resumo de privacidade e o que o HomeVault faz';

  @override
  String get settingsHelpSupport => 'Ajuda e suporte';

  @override
  String get settingsHelpSupportSubtitle =>
      'Guias de configuração, segurança e resolução de problemas';

  @override
  String get settingsHelpDialogContent =>
      'O HomeVault inclui guias passo a passo na pasta docs/ do projeto:\n\n• Configuração do Google Drive e OAuth\n• Notas de privacidade e segurança\n• Chave segura de cópia e automação\n• Resolução de problemas de sincronização do Drive\n• Compilação de versão, assinatura e testes no dispositivo\n\nPara o estado do Drive em tempo real, abra Sincronização Google Drive → Diagnóstico.';

  @override
  String get settingsBackupSyncStatus => 'Estado das cópias e sincronização';

  @override
  String get settingsStatusAutomaticBackups => 'Cópias automáticas';

  @override
  String get settingsStatusBackupKey => 'Chave de cópia';

  @override
  String get settingsStatusLastBackup => 'Última cópia automática';

  @override
  String get settingsStatusLastSync => 'Última sincronização automática';

  @override
  String get conditionNew => 'Novo';

  @override
  String get conditionGood => 'Bom';

  @override
  String get conditionUsed => 'Usado';

  @override
  String get conditionNeedsRepair => 'Precisa de reparação';

  @override
  String get conditionDamaged => 'Danificado';

  @override
  String get conditionUnknown => 'Desconhecido';

  @override
  String get fieldTypeText => 'Texto';

  @override
  String get fieldTypeLongText => 'Texto longo';

  @override
  String get fieldTypeInteger => 'Número inteiro';

  @override
  String get fieldTypeDecimal => 'Número decimal';

  @override
  String get fieldTypeCurrency => 'Moeda';

  @override
  String get fieldTypeDate => 'Data';

  @override
  String get fieldTypeBoolean => 'Sim / Não';

  @override
  String get fieldTypeSingleSelect => 'Seleção única';

  @override
  String get fieldTypeMultiSelect => 'Seleção múltipla';

  @override
  String get fieldTypeBarcode => 'Código de barras';

  @override
  String get fieldTypeUrl => 'URL';

  @override
  String get fieldTypeDimensions => 'Dimensões';

  @override
  String get fieldTypeWeight => 'Peso';

  @override
  String get backupConfirmStoreKeyReason =>
      'Confirme para guardar uma chave de cópia de segurança';

  @override
  String get backupPasswordTitle => 'Palavra-passe da cópia de segurança';

  @override
  String get backupStoreKeyMessage =>
      'Introduza a palavra-passe utilizada para encriptar as suas cópias de segurança. O HomeVault irá guardar apenas uma CHAVE encriptada (nunca a palavra-passe) para que as cópias de segurança automáticas possam ser executadas. Utilize a mesma palavra-passe que usa nas cópias de segurança manuais e na sincronização com o Drive.';

  @override
  String get backupKeyStoredSecurely =>
      'Chave de cópia de segurança guardada em segurança.';

  @override
  String get backupCouldNotStoreKey =>
      'Não foi possível guardar a chave de cópia de segurança.';

  @override
  String get backupConfirmRemoveStoredKeyReason =>
      'Confirme para remover a chave de cópia de segurança guardada';

  @override
  String get backupRemoveStoredKeyTitle =>
      'Remover a chave de cópia de segurança guardada?';

  @override
  String get backupRemoveStoredKeyMessage =>
      'As cópias de segurança automáticas e em segundo plano serão interrompidas até guardar novamente uma chave. As cópias de segurança e o inventário existentes NÃO são eliminados.';

  @override
  String get backupStoredKeyRemoved =>
      'Chave de cópia de segurança guardada removida.';

  @override
  String get backupAutoSyncDriveFailedStatus =>
      'A sincronização automática com o Drive não foi concluída. Abra o Google Drive para sincronizar manualmente.';

  @override
  String get backupRunningTestBackup =>
      'A executar cópia de segurança de teste…';

  @override
  String get backupTestNotCreated =>
      'Cópia de segurança de teste não criada: não existe uma chave utilizável ou já está uma cópia de segurança em execução. Tente novamente dentro de momentos.';

  @override
  String get backupTestSkippedStatus =>
      'Cópia de segurança de teste ignorada: não existe uma chave utilizável ou já está uma cópia de segurança em execução.';

  @override
  String get backupTestCreated =>
      'Cópia de segurança de teste criada com sucesso.';

  @override
  String get backupTestFailed => 'Falha na cópia de segurança de teste.';

  @override
  String get backupTestFailedStatus => 'Falha na cópia de segurança de teste.';

  @override
  String get backupConfirmCreateReason =>
      'Confirme para criar uma cópia de segurança';

  @override
  String get backupSetPasswordTitle =>
      'Definir palavra-passe da cópia de segurança';

  @override
  String get backupCreatePasswordMessage =>
      'Esta palavra-passe encripta a sua cópia de segurança. Se a perder, a cópia de segurança não poderá ser recuperada.';

  @override
  String backupCreateFailed(String error) {
    return 'Falha na cópia de segurança: $error';
  }

  @override
  String backupCreated(int itemsCount) {
    return 'Cópia de segurança criada: $itemsCount itens';
  }

  @override
  String backupShareFailed(String error) {
    return 'Falha na partilha: $error';
  }

  @override
  String get backupDeleteTitle => 'Eliminar cópia de segurança?';

  @override
  String get backupDeleted => 'Cópia de segurança eliminada';

  @override
  String backupDeleteFailed(String error) {
    return 'Falha ao eliminar: $error';
  }

  @override
  String get backupConfirmInspectReason =>
      'Confirme para inspecionar esta cópia de segurança';

  @override
  String backupReadFailed(String error) {
    return 'Não foi possível ler a cópia de segurança: $error';
  }

  @override
  String get backupConfirmRestoreReason =>
      'Confirme para restaurar uma cópia de segurança';

  @override
  String get backupReplaceAllDataTitle => 'Substituir todos os dados?';

  @override
  String get backupReplaceAllDataMessage =>
      'Isto substitui TODOS os dados atuais pela cópia de segurança. Primeiro, é criada uma cópia de segurança dos dados atuais. A aplicação irá aplicar o restauro no próximo arranque.';

  @override
  String get backupReplaceAction => 'Substituir';

  @override
  String backupRestoreFailed(String error) {
    return 'Falha no restauro: $error';
  }

  @override
  String get backupRestartRequiredTitle => 'Reinício necessário';

  @override
  String get backupRestartRequiredMessage =>
      'A cópia de segurança será aplicada da próxima vez que abrir o HomeVault. Feche e reabra a aplicação.';

  @override
  String backupMergeFailed(String error) {
    return 'Falha ao unir: $error';
  }

  @override
  String get backupImportCompleteTitle => 'Importação concluída';

  @override
  String backupImportCompleteSummary(
    int itemsImported,
    int homesImported,
    int roomsImported,
    int duplicatesSkipped,
    int duplicatesReplaced,
    int photosRestored,
    int attachmentsRestored,
    int warningsCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      warningsCount,
      locale: localeName,
      other: '\n\n$warningsCount avisos.',
      one: '\n\n1 aviso.',
      zero: '',
    );
    return 'Itens importados: $itemsImported\nCasas: $homesImported  Divisões: $roomsImported\nDuplicados ignorados: $duplicatesSkipped\nDuplicados substituídos: $duplicatesReplaced\nFotografias: $photosRestored  Anexos: $attachmentsRestored$_temp0';
  }

  @override
  String get backupEnterPasswordTitle =>
      'Introduzir palavra-passe da cópia de segurança';

  @override
  String get backupEnterPasswordMessage =>
      'Introduza a palavra-passe utilizada para criar esta cópia de segurança.';

  @override
  String get backupChooseImportModeTitle =>
      'Como deve esta cópia de segurança ser aplicada?';

  @override
  String get backupReplaceAllData => 'Substituir todos os dados';

  @override
  String get backupReplaceAllDataSubtitle =>
      'Apagar os dados atuais e restaurar a cópia de segurança';

  @override
  String get backupMergeIntoCurrentData => 'Unir aos dados atuais';

  @override
  String get backupMergeIntoCurrentDataSubtitle =>
      'Adicionar novos registos e tratar duplicados';

  @override
  String get backupChooseDuplicateStrategyTitle => 'Quando um item já existe…';

  @override
  String get backupSkipDuplicatesSafest => 'Ignorar duplicados (mais seguro)';

  @override
  String get backupKeepBoth => 'Manter ambos';

  @override
  String get backupReplaceWithImported => 'Substituir pelo importado';

  @override
  String get backupReplaceWithImportedSubtitle => 'Substitui itens existentes';

  @override
  String get backupKeepMostRecentlyUpdated =>
      'Manter o atualizado mais recentemente';

  @override
  String get backupDetailsTitle => 'Detalhes da cópia de segurança';

  @override
  String get backupTypeLabel => 'Tipo';

  @override
  String get backupCreatedLabel => 'Criada em';

  @override
  String get backupSchemaVersionLabel => 'Versão do esquema';

  @override
  String get backupHomesLabel => 'Casas';

  @override
  String get backupRoomsLabel => 'Divisões';

  @override
  String get backupItemsLabel => 'Itens';

  @override
  String get backupPhotosLabel => 'Fotografias';

  @override
  String get backupAttachmentsLabel => 'Anexos';

  @override
  String get backupEncryptionLabel => 'Encriptação';

  @override
  String get backupAutomaticBackupsTitle => 'Cópias de segurança automáticas';

  @override
  String get backupStatusSection => 'Estado';

  @override
  String backupStatusError(String error) {
    return 'Erro de estado: $error';
  }

  @override
  String backupKeyError(String error) {
    return 'Erro da chave: $error';
  }

  @override
  String get backupSecureBackupKeySection =>
      'Chave de cópia de segurança segura';

  @override
  String get backupBackgroundBackupsSection =>
      'Cópias de segurança em segundo plano';

  @override
  String backupSettingsError(String error) {
    return 'Erro das definições: $error';
  }

  @override
  String get backupTestSection => 'Teste';

  @override
  String get backupRunTestNow => 'Executar cópia de segurança de teste agora';

  @override
  String get backupTestNowSubtitle =>
      'Cria um instantâneo encriptado com a chave guardada';

  @override
  String get backupHowThisWorks => 'Como funciona';

  @override
  String get backupAutomaticIntro =>
      'O HomeVault nunca guarda a palavra-passe da sua cópia de segurança. Para executar cópias de segurança automaticamente, guarda uma CHAVE encriptada derivada da sua palavra-passe, protegida pelo Android Keystore. Pode removê-la em qualquer altura. Destina-se à conveniência pessoal/familiar, não a utilização de alta segurança.';

  @override
  String get backupLastAutomaticBackup =>
      'Última cópia de segurança automática';

  @override
  String get backupLastAutomaticSync => 'Última sincronização automática';

  @override
  String get backupLastAttempt => 'Última tentativa';

  @override
  String get backupOutcomeSuccess => 'Sucesso';

  @override
  String get backupOutcomeSkipped => 'Ignorada';

  @override
  String get backupOutcomeFailed => 'Falhou';

  @override
  String backupLastAttemptValue(String when, String outcome) {
    return '$when · $outcome';
  }

  @override
  String get backupKeyStoredBackgroundEnabled =>
      'Chave segura guardada · segundo plano ativo';

  @override
  String get backupKeyStoredForegroundOnly =>
      'Chave segura guardada · apenas em primeiro plano';

  @override
  String get backupKeyTitle => 'Chave de cópia de segurança';

  @override
  String backupSinceDate(String date) {
    return 'desde\n$date';
  }

  @override
  String get backupReplaceStoredKey =>
      'Substituir chave de cópia de segurança guardada';

  @override
  String get backupStoreKey => 'Guardar chave de cópia de segurança';

  @override
  String get backupKeyRequiresPin =>
      'Requer PIN/biometria · palavra-passe não guardada';

  @override
  String get backupRemoveStoredKey =>
      'Remover chave de cópia de segurança guardada';

  @override
  String get backupRemoveStoredKeySubtitle =>
      'Interrompe as cópias de segurança automáticas; mantém os seus dados';

  @override
  String get backupAllowBackgroundKeyUse =>
      'Permitir utilização da chave em segundo plano';

  @override
  String get backupAllowBackgroundKeyUseSubtitle =>
      'Permitir que cópias de segurança agendadas usem a chave guardada enquanto a aplicação está fechada';

  @override
  String get backupScheduledBackground =>
      'Cópias de segurança agendadas em segundo plano';

  @override
  String backupScheduledBackgroundInterval(int hours) {
    return 'Aproximadamente a cada $hours h quando as condições permitirem';
  }

  @override
  String get backupRequiresBackgroundEnabledKey =>
      'Requer uma chave com segundo plano ativo acima';

  @override
  String get backupWifiOnly => 'Apenas Wi‑Fi (sem taxação)';

  @override
  String get backupOnlyWhileCharging => 'Apenas durante o carregamento';

  @override
  String get backupAutoUploadDrivePublisher =>
      'Envio automático para o Google Drive (publicador)';

  @override
  String get backupAutoUploadDrivePublisherSubtitle =>
      'Envia na próxima sincronização em primeiro plano; o envio em segundo plano é feito com melhor esforço';

  @override
  String get backupPasswordExplainer =>
      'PIN da aplicação vs palavra-passe da cópia de segurança: o PIN da aplicação desbloqueia o HomeVault neste dispositivo. A palavra-passe da cópia de segurança encripta os ficheiros .hvbackup e é necessária para os restaurar. São segredos diferentes. O HomeVault guarda apenas um hash com sal do seu PIN e uma chave encriptada derivada da palavra-passe da cópia de segurança — nunca a própria palavra-passe.';

  @override
  String get backupRestoreTitle => 'Cópia de segurança e restauro';

  @override
  String get backupCreateSection => 'Criar cópia de segurança';

  @override
  String get backupCreateIntro =>
      'As cópias de segurança são encriptadas com uma palavra-passe à sua escolha. Guarde-a em segurança — não pode ser recuperada.';

  @override
  String get backupFullBackup => 'Cópia de segurança completa';

  @override
  String get backupLightDataOnly => 'Leve (apenas dados)';

  @override
  String get backupRestoreFromFile => 'Restaurar a partir de ficheiro';

  @override
  String get backupRestoreFromFileSubtitle =>
      'Importar um ficheiro .hvbackup do seu dispositivo';

  @override
  String get backupAutomaticBackupsInSessionSection =>
      'Cópias de segurança automáticas (na sessão)';

  @override
  String get backupSyncSection => 'Sincronização';

  @override
  String get backupHistorySection => 'Histórico de cópias de segurança';

  @override
  String backupHistoryError(String error) {
    return 'Erro do histórico: $error';
  }

  @override
  String get backupNoBackupsYet => 'Ainda não existem cópias de segurança.';

  @override
  String get backupAutomaticSnapshots => 'Instantâneos automáticos';

  @override
  String get backupAutomaticSnapshotsSubtitle =>
      'Executa enquanto a aplicação está aberta e existe uma palavra-passe definida nesta sessão';

  @override
  String get backupSnapshotsToKeep => 'Instantâneos a manter';

  @override
  String backupSnapshotsMostRecent(int count) {
    return '$count mais recentes';
  }

  @override
  String get backupInSessionSnapshotsNote =>
      'Os instantâneos na sessão só são executados enquanto a aplicação está aberta e existe uma palavra-passe definida nesta sessão. Para cópias de segurança executadas enquanto a aplicação está fechada, guarde uma chave de cópia de segurança em \"Cópias de segurança automáticas\".';

  @override
  String get backupAutomaticBackupsSubtitle =>
      'Chave segura, agendamento em segundo plano e estado';

  @override
  String backupRecordSizeSuffix(String size) {
    return ' · $size MB';
  }

  @override
  String backupRecordSubtitle(String type, String date, String sizeSuffix) {
    return '$type · $date$sizeSuffix';
  }

  @override
  String get backupRestoreAction => 'Restaurar';

  @override
  String get backupInspectAction => 'Inspecionar';

  @override
  String get backupPasswordMinLengthError => 'Utilize pelo menos 6 caracteres.';

  @override
  String get backupPasswordsDoNotMatch => 'As palavras-passe não coincidem.';

  @override
  String get backupPasswordLabel => 'Palavra-passe';

  @override
  String get backupRepeatPasswordLabel => 'Repetir palavra-passe';

  @override
  String get backupTypeFull => 'Completa';

  @override
  String get backupTypeLight => 'Leve';

  @override
  String get dashboardMetricHomes => 'Casas';

  @override
  String get dashboardMetricRooms => 'Divisões';

  @override
  String get dashboardMetricItems => 'Artigos';

  @override
  String get dashboardMetricEstimatedValue => 'Valor estimado';

  @override
  String get dashboardMetricPhotos => 'Fotos';

  @override
  String get dashboardMetricWithAttachment => 'Com anexo';

  @override
  String get dashboardMetricNoPhotos => 'Sem fotos';

  @override
  String get dashboardMetricNoAttachment => 'Sem anexo';

  @override
  String dashboardWarrantyExpiringSoon(int count) {
    return 'Garantias a expirar em breve ($count)';
  }

  @override
  String get dashboardNoWarrantiesExpiring =>
      'Sem garantias a expirar nos próximos 30 dias';

  @override
  String get dashboardValueByHome => 'Valor por casa';

  @override
  String get dashboardNoItemsYet => 'Ainda não há artigos';

  @override
  String get dashboardTopRoomsByValue => 'Principais divisões por valor';

  @override
  String get dashboardTopCategories => 'Principais categorias';

  @override
  String get dashboardItemsByCondition => 'Artigos por estado';

  @override
  String get dashboardRecentlyAdded => 'Adicionados recentemente';

  @override
  String get dashboardNothingYet => 'Ainda nada';

  @override
  String get dashboardRecentlyUpdated => 'Atualizados recentemente';

  @override
  String dashboardItemsWithoutBarcode(int count) {
    return 'Artigos sem código de barras ($count)';
  }

  @override
  String get dashboardAllItemsHaveBarcode =>
      'Todos os artigos têm código de barras';

  @override
  String get dashboardOpenSearchReviewBarcode =>
      'Abra a Pesquisa para rever artigos por código de barras';

  @override
  String get homesTitle => 'Casas';

  @override
  String get homesNewHome => 'Nova casa';

  @override
  String get homesEmptyTitle => 'Ainda não há casas';

  @override
  String get homesEmptyMessage =>
      'Crie a sua primeira casa ou inventário para começar.';

  @override
  String get homesDetailTitle => 'Casa';

  @override
  String get homesExportToExcel => 'Exportar para Excel';

  @override
  String get homesNewRoom => 'Nova divisão';

  @override
  String get homesNotFound => 'Casa não encontrada';

  @override
  String get homesRooms => 'Divisões';

  @override
  String get homesNoRoomsYet => 'Ainda não há divisões';

  @override
  String get homesNoRoomsMessage =>
      'Adicione divisões como Cozinha, Quarto, Garagem.';

  @override
  String homesFloorLabel(String floor) {
    return 'Piso: $floor';
  }

  @override
  String homesDeleteConfirm(String name) {
    return 'Eliminar $name?';
  }

  @override
  String get homesDeleteSoftDeleteMessage =>
      'Esta ação pode ser revertida mais tarde (eliminação lógica).';

  @override
  String get homesDetailDeleteSubject => 'casa';

  @override
  String get homesEditHome => 'Editar casa';

  @override
  String get homesNameLabel => 'Nome *';

  @override
  String get homesNameRequired => 'O nome é obrigatório';

  @override
  String get homesDescriptionLabel => 'Descrição';

  @override
  String get homesAddressLabel => 'Morada';

  @override
  String get homesIconLabel => 'Ícone (emoji ou nome, opcional)';

  @override
  String get homesSaveChanges => 'Guardar alterações';

  @override
  String get homesCreateHome => 'Criar casa';

  @override
  String get itemsDetailTitle => 'Artigo';

  @override
  String get itemsNewTitle => 'Novo artigo';

  @override
  String get itemsEditTitle => 'Editar artigo';

  @override
  String get itemsNotFound => 'Artigo não encontrado';

  @override
  String get itemsItemTarget => 'artigo';

  @override
  String get itemsPhotoTarget => 'fotografia';

  @override
  String get itemsAttachmentTarget => 'anexo';

  @override
  String itemsDeleteTargetTitle(String target) {
    return 'Eliminar $target?';
  }

  @override
  String get itemsDeleteSoftDeleteMessage =>
      'Pode ser restaurado mais tarde (eliminação reversível).';

  @override
  String get itemsQrTitle => 'QR do artigo';

  @override
  String get itemsFieldsTitle => 'Campos do artigo';

  @override
  String get itemsQuantityLabel => 'Quantidade';

  @override
  String get itemsConditionLabel => 'Estado';

  @override
  String get itemsBrandLabel => 'Marca';

  @override
  String get itemsModelLabel => 'Modelo';

  @override
  String get itemsSerialNumberLabel => 'Número de série';

  @override
  String get itemsBarcodeLabel => 'Código de barras';

  @override
  String get itemsPurchaseDateLabel => 'Data de compra';

  @override
  String get itemsPurchasePriceLabel => 'Preço de compra';

  @override
  String get itemsEstimatedValueLabel => 'Valor estimado';

  @override
  String get itemsTotalEstimatedLabel => 'Total estimado';

  @override
  String get itemsWarrantyUntilLabel => 'Garantia até';

  @override
  String get itemsNotesLabel => 'Notas';

  @override
  String get itemsQrValueLabel => 'Valor QR';

  @override
  String get itemsCustomFieldsTitle => 'Campos personalizados';

  @override
  String get itemsHomeAndRoomRequired => 'A casa e a divisão são obrigatórias.';

  @override
  String get itemsNameRequiredLabel => 'Nome *';

  @override
  String get itemsNameRequiredError => 'O nome é obrigatório';

  @override
  String get itemsHomeRequiredLabel => 'Casa *';

  @override
  String get itemsRoomRequiredLabel => 'Divisão *';

  @override
  String get itemsCategoryLabel => 'Categoria';

  @override
  String get itemsSubcategoryLabel => 'Subcategoria';

  @override
  String get itemsDescriptionLabel => 'Descrição';

  @override
  String get itemsMoreDetailsTitle => 'Mais detalhes';

  @override
  String get itemsScanBarcodeTooltip => 'Ler código de barras';

  @override
  String get itemsUnspecified => 'Não especificado';

  @override
  String get itemsSaveChanges => 'Guardar alterações';

  @override
  String get itemsCreateItem => 'Criar artigo';

  @override
  String get itemsPickDate => 'Escolher';

  @override
  String get itemsAttachmentTitle => 'Anexo';

  @override
  String get itemsReplaceAttachment => 'Substituir';

  @override
  String get itemsNoAttachment => 'Sem anexo';

  @override
  String itemsCouldNotSaveAttachment(Object error) {
    return 'Não foi possível guardar o anexo: $error';
  }

  @override
  String get itemsFileNoLongerExists => 'O ficheiro já não existe.';

  @override
  String itemsCouldNotOpenFile(Object error) {
    return 'Não foi possível abrir o ficheiro: $error';
  }

  @override
  String itemsCouldNotRemove(Object error) {
    return 'Não foi possível remover: $error';
  }

  @override
  String itemsPhotosCount(int count, int max) {
    return 'Fotografias ($count/$max)';
  }

  @override
  String get itemsAddPhoto => 'Adicionar fotografia';

  @override
  String get itemsTakePhoto => 'Tirar fotografia';

  @override
  String get itemsChooseFromGallery => 'Escolher da galeria';

  @override
  String itemsCouldNotAddPhoto(Object error) {
    return 'Não foi possível adicionar a fotografia: $error';
  }

  @override
  String get itemsNoPhotosYet => 'Ainda sem fotografias';

  @override
  String get materialFieldLabel => 'Material';

  @override
  String get materialMetal => 'Metal';

  @override
  String get materialWood => 'Madeira';

  @override
  String get materialPlastic => 'Plástico';

  @override
  String get materialRubber => 'Borracha';

  @override
  String get materialGlass => 'Vidro';

  @override
  String get materialCeramic => 'Cerâmica';

  @override
  String get materialFabric => 'Tecido';

  @override
  String get materialLeather => 'Couro';

  @override
  String get materialPaper => 'Papel';

  @override
  String get materialStone => 'Pedra';

  @override
  String get materialConcrete => 'Betão';

  @override
  String get materialComposite => 'Compósito';

  @override
  String get materialOther => 'Outro';

  @override
  String get exportTitle => 'Exportar para Excel';

  @override
  String get exportNoHomesTitle => 'Sem casas para exportar';

  @override
  String get exportNoHomesMessage => 'Crie primeiro uma casa.';

  @override
  String get exportChooseHomeDescription =>
      'Escolha uma casa para exportar. É gerado um ficheiro .xlsx com uma folha de resumo e uma folha por divisão.';

  @override
  String get exportConfirmReason => 'Confirme para exportar os seus dados';

  @override
  String exportFailed(String error) {
    return 'Falha ao exportar: $error';
  }

  @override
  String get exportComplete => 'Exportação concluída';

  @override
  String get exportOpenFile => 'Abrir ficheiro';

  @override
  String exportOpenFailed(String message) {
    return 'Não foi possível abrir o ficheiro: $message';
  }

  @override
  String get exportShareFile => 'Partilhar ficheiro';

  @override
  String get onboardingWelcomeTitle => 'Bem-vindo ao HomeVault';

  @override
  String get onboardingWelcomeBody =>
      'Um inventário privado e offline-first para a sua casa e os artigos da família. Os seus dados ficam no seu dispositivo.';

  @override
  String get onboardingOrganiseTitle => 'Organize os seus artigos';

  @override
  String get onboardingOrganiseBody =>
      'Crie casas e divisões e adicione artigos com fotografias, valores e detalhes personalizados.';

  @override
  String get onboardingLockTitle => 'Proteja a aplicação';

  @override
  String get onboardingLockBody =>
      'Opcionalmente, proteja a aplicação com um PIN e desbloqueio biométrico. Configure isto mais tarde em Definições → Segurança.';

  @override
  String get onboardingBackupsTitle => 'Cópias de segurança encriptadas';

  @override
  String get onboardingBackupsBody =>
      'Crie cópias de segurança protegidas por palavra-passe. O HomeVault encripta-as no dispositivo — a sua palavra-passe nunca é guardada.';

  @override
  String get onboardingDriveTitle => 'Sincronização opcional com Google Drive';

  @override
  String get onboardingDriveBody =>
      'Guarde cópias de segurança encriptadas no seu Google Drive. É totalmente opcional — ligue-o nas Definições quando quiser.';

  @override
  String get onboardingGetStarted => 'Começar';

  @override
  String get scannerBarcodeTitle => 'Ler código de barras';

  @override
  String get scannerQrTitle => 'Ler código QR';

  @override
  String get scannerToggleTorch => 'Alternar lanterna';

  @override
  String get scannerSwitchCamera => 'Trocar câmara';

  @override
  String get scannerPointAtBarcode =>
      'Aponte a câmara para um código de barras';

  @override
  String get scannerPointAtHomeVaultQr =>
      'Aponte a câmara para um código QR do HomeVault';

  @override
  String get scannerUnsupportedQr => 'Código QR não suportado.';

  @override
  String get scannerItemNotFound =>
      'Artigo não encontrado nesta base de dados local.';

  @override
  String get scannerRoomNotFound =>
      'Divisão não encontrada nesta base de dados local.';

  @override
  String get scannerCameraPermissionRequired =>
      'É necessária permissão da câmara para ler códigos. Ative-a nas definições do sistema.';

  @override
  String get scannerCameraCouldNotStart => 'Não foi possível iniciar a câmara.';

  @override
  String qrShareFailed(String error) {
    return 'Não foi possível partilhar o código QR: $error';
  }

  @override
  String get searchScanQr => 'Ler código QR';

  @override
  String get searchByBarcode => 'Pesquisar por código de barras';

  @override
  String get searchHint => 'Pesquisar nome, marca, série, notas…';

  @override
  String get searchHomeFilter => 'Casa';

  @override
  String get searchAllHomes => 'Todas as casas';

  @override
  String get searchCategoryFilter => 'Categoria';

  @override
  String get searchAllCategories => 'Todas as categorias';

  @override
  String get searchConditionFilter => 'Estado';

  @override
  String get searchAnyCondition => 'Qualquer estado';

  @override
  String get searchConditionNew => 'Novo';

  @override
  String get searchConditionGood => 'Bom';

  @override
  String get searchConditionUsed => 'Usado';

  @override
  String get searchConditionNeedsRepair => 'Precisa de reparação';

  @override
  String get searchConditionDamaged => 'Danificado';

  @override
  String get searchConditionUnknown => 'Desconhecido';

  @override
  String get searchSortFilter => 'Ordenar';

  @override
  String get searchSortRecentlyUpdated => 'Atualizados recentemente';

  @override
  String get searchSortNameAz => 'Nome A-Z';

  @override
  String get searchSortCategory => 'Categoria';

  @override
  String get searchSortEstimatedValue => 'Valor estimado';

  @override
  String get searchNoItemsFound => 'Nenhum artigo encontrado';

  @override
  String get searchTryChangingSearchFilters =>
      'Experimente alterar a pesquisa ou os filtros.';

  @override
  String get aboutTitle => 'Sobre o HomeVault';

  @override
  String aboutVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get aboutSummary =>
      'O HomeVault ajuda-o a saber tudo o que tem em casa. Catalogue os seus bens divisão a divisão — com fotografias, valores, documentos e detalhes personalizados — para saber sempre o que possui, quanto vale e onde está. É ideal para inventários domésticos, registos para o seguro, mudanças de casa ou simplesmente para se manter organizado. O HomeVault funciona totalmente offline: não precisa de criar conta nem existe servidor, por isso os seus dados ficam privados no seu dispositivo.';

  @override
  String get aboutAuthorTitle => 'Sobre o autor';

  @override
  String get aboutAuthorText =>
      'O HomeVault foi criado por Rui Casaca, que concebeu e desenvolveu a aplicação para tornar a gestão de inventário pessoal e familiar simples, privada e segura.';

  @override
  String get aboutPrivacyTitle => 'A sua privacidade';

  @override
  String get aboutPrivacyLocalStorage =>
      'Todo o inventário, fotografias e anexos são guardados localmente numa base de dados no dispositivo.';

  @override
  String get aboutPrivacyNoTracking =>
      'Sem análises, sem anúncios, sem rastreio e sem servidores de terceiros.';

  @override
  String get aboutPrivacyEncryptedBackups =>
      'As cópias de segurança são encriptadas (AES-GCM) no seu dispositivo antes de serem gravadas ou carregadas.';

  @override
  String get aboutPrivacyDriveSync =>
      'A sincronização opcional com Google Drive guarda apenas ficheiros de cópia de segurança ENCRIPTADOS no seu Google Drive. Não podem ser lidos sem a sua palavra-passe da cópia de segurança.';

  @override
  String get aboutPrivacyPasswordNeverStored =>
      'A sua palavra-passe da cópia de segurança nunca é guardada. Apenas é mantida uma chave encriptada, protegida pelo Android Keystore, para permitir cópias automáticas.';

  @override
  String get aboutPrivacyUninstall =>
      'Ao desinstalar a aplicação, os dados locais e a chave guardada são removidos. Os ficheiros de cópia de segurança existentes não são eliminados.';

  @override
  String get aboutSecurityTitle => 'Segurança';

  @override
  String get aboutSecurityAppLock =>
      'Bloqueio opcional da aplicação com PIN e desbloqueio biométrico.';

  @override
  String get aboutSecurityEncryptedBackups =>
      'Cópias de segurança encriptadas com uma palavra-passe que só conhece.';

  @override
  String get aboutSecurityNoPasswordLogs =>
      'O HomeVault nunca regista palavras-passe nem chaves de encriptação.';

  @override
  String get aboutTechnicalDetails => 'Detalhes técnicos';

  @override
  String get aboutAppVersionLabel => 'Versão da aplicação';

  @override
  String get aboutDatabaseLabel => 'Base de dados';

  @override
  String get aboutDatabaseValue => 'SQLite local (Drift)';

  @override
  String get aboutSchemaVersionLabel => 'Versão do esquema';

  @override
  String get aboutBackupFormatLabel => 'Formato da cópia de segurança';

  @override
  String aboutBackupFormatVersion(int version) {
    return 'v$version';
  }

  @override
  String get aboutDocsNote =>
      'Tem alguma questão ou sugestão? O HomeVault foi pensado para ser simples e intuitivo, e os seus dados ficam sempre consigo.';

  @override
  String sharedConfirmDeleteTitle(String label) {
    return 'Eliminar $label?';
  }

  @override
  String get sharedSoftDeleteBody =>
      'Pode ser restaurado mais tarde (eliminação reversível).';

  @override
  String get sharedColor => 'Cor';

  @override
  String get roomsTitle => 'Divisão';

  @override
  String get roomsQrTooltip => 'QR da divisão';

  @override
  String get roomsNewItem => 'Novo artigo';

  @override
  String get roomsNotFound => 'Divisão não encontrada';

  @override
  String get roomsItemsTitle => 'Artigos';

  @override
  String get roomsNoItemsYet => 'Ainda não existem artigos';

  @override
  String get roomsNoItemsMessage => 'Adicione artigos guardados nesta divisão.';

  @override
  String get roomsDeleteRoomTitle => 'Eliminar divisão?';

  @override
  String get roomsSoftDeleteMessage =>
      'Pode ser restaurada mais tarde (eliminação reversível).';

  @override
  String get roomsEditTitle => 'Editar divisão';

  @override
  String get roomsNewTitle => 'Nova divisão';

  @override
  String get roomsNameLabel => 'Nome *';

  @override
  String get roomsNameRequired => 'O nome é obrigatório';

  @override
  String get roomsDescriptionLabel => 'Descrição';

  @override
  String get roomsFloorLabel => 'Piso';

  @override
  String get roomsIconLabel => 'Ícone (emoji ou nome, opcional)';

  @override
  String get roomsCreateRoom => 'Criar divisão';

  @override
  String get categoriesTitle => 'Categorias';

  @override
  String get categoriesNewCategory => 'Nova categoria';

  @override
  String get categoriesEmpty => 'Sem categorias';

  @override
  String get categoriesDefault => 'Predefinida';

  @override
  String get categoriesDetailTitle => 'Categoria';

  @override
  String get categoriesNewSubcategory => 'Nova subcategoria';

  @override
  String get categoriesNotFound => 'Categoria não encontrada';

  @override
  String get categoriesCustomFieldsTitle => 'Campos personalizados';

  @override
  String get categoriesCustomFieldsSubtitle =>
      'Campos aplicados aos artigos nesta categoria';

  @override
  String get categoriesCategoryFieldsTitle => 'Campos da categoria';

  @override
  String get categoriesSubcategoriesTitle => 'Subcategorias';

  @override
  String get categoriesEmptySubcategories => 'Sem subcategorias';

  @override
  String get categoriesSubcategoryFieldsTitle => 'Campos da subcategoria';

  @override
  String get categoriesDeleteCategoryTitle => 'Eliminar categoria?';

  @override
  String get categoriesDeleteSubcategoryTitle => 'Eliminar subcategoria?';

  @override
  String get categoriesSoftDeleteMessage =>
      'Pode ser restaurada mais tarde (eliminação reversível).';

  @override
  String get categoriesEditCategoryTitle => 'Editar categoria';

  @override
  String get categoriesNewCategoryTitle => 'Nova categoria';

  @override
  String get categoriesNameLabel => 'Nome *';

  @override
  String get categoriesNameRequired => 'O nome é obrigatório';

  @override
  String get categoriesIconLabel => 'Ícone (emoji ou nome, opcional)';

  @override
  String get categoriesCreateCategory => 'Criar categoria';

  @override
  String get categoriesEditSubcategoryTitle => 'Editar subcategoria';

  @override
  String get categoriesNewSubcategoryTitle => 'Nova subcategoria';

  @override
  String get categoriesCreateSubcategory => 'Criar subcategoria';

  @override
  String get customFieldsNewField => 'Novo campo';

  @override
  String get customFieldsEmptyTitle => 'Sem campos personalizados';

  @override
  String get customFieldsEmptyMessage =>
      'Adicione campos específicos a este âmbito.';

  @override
  String get customFieldsDeleteFieldTitle => 'Eliminar campo?';

  @override
  String get customFieldsSoftDeleteMessage =>
      'Pode ser restaurado mais tarde (eliminação reversível).';

  @override
  String get customFieldsEditFieldTitle => 'Editar campo';

  @override
  String get customFieldsNewFieldTitle => 'Novo campo';

  @override
  String get customFieldsNameLabel => 'Nome *';

  @override
  String get customFieldsNameRequired => 'O nome é obrigatório';

  @override
  String get customFieldsTypeLabel => 'Tipo de campo';

  @override
  String get customFieldsOptionsLabel => 'Opções (separadas por vírgula)';

  @override
  String get customFieldsOptionsHint => 'ex.: Pequeno, Médio, Grande';

  @override
  String get customFieldsDefaultValueLabel => 'Valor predefinido';

  @override
  String get customFieldsSortOrderLabel => 'Ordem de apresentação';

  @override
  String get customFieldsRequiredSwitch => 'Obrigatório';

  @override
  String get customFieldsCreateField => 'Criar campo';

  @override
  String get customFieldsPickDate => 'Escolher';

  @override
  String customFieldsRequiredTypeSubtitle(String fieldType) {
    return '$fieldType · obrigatório';
  }

  @override
  String customFieldsRequiredFieldLabel(String fieldName) {
    return '$fieldName *';
  }

  @override
  String customFieldsRequiredError(String fieldName) {
    return '$fieldName é obrigatório';
  }

  @override
  String get securityUnlock => 'Desbloquear';

  @override
  String securityTooManyAttempts(int seconds) {
    return 'Demasiadas tentativas. Tente novamente dentro de ${seconds}s.';
  }

  @override
  String securityIncorrectPin(String remaining) {
    return 'PIN incorreto. $remaining';
  }

  @override
  String securityAttemptsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count tentativas.',
      one: 'Resta 1 tentativa.',
    );
    return '$_temp0';
  }

  @override
  String get securityBiometricUnlockUnavailable =>
      'O desbloqueio biométrico está indisponível. Utilize o PIN.';

  @override
  String get securityBiometricLockedOut =>
      'Biometria bloqueada. Utilize antes o PIN.';

  @override
  String get securityEnterPinToUnlock => 'Introduza o PIN para desbloquear';

  @override
  String get securityForgotPin => 'Esqueceu-se do PIN?';

  @override
  String get securityConfirmBackupRestore =>
      'Confirme para continuar com a cópia de segurança e restauro';

  @override
  String get securityConfirmExportData =>
      'Confirme para exportar os seus dados';

  @override
  String get securityConfirmChangeSecuritySettings =>
      'Confirme para alterar as definições de segurança';

  @override
  String get securityEnterPin => 'Introduzir PIN';

  @override
  String get securityConfirmIdentity => 'Confirme a sua identidade';

  @override
  String get securityResetAppLockQuestion => 'Repor o bloqueio da aplicação?';

  @override
  String get securityResetAppLockBody =>
      'Isto desativa o bloqueio da aplicação e remove o PIN e o desbloqueio biométrico. As suas casas, itens, fotografias e cópias de segurança NÃO são eliminados.\n\nA palavra-passe da cópia de segurança é separada e não é afetada.\n\nA segurança do HomeVault destina-se à privacidade pessoal/familiar, pelo que esta opção de recuperação está intencionalmente disponível.';

  @override
  String get securityResetAppLock => 'Repor bloqueio da aplicação';

  @override
  String get securityAppLockReset => 'O bloqueio da aplicação foi reposto.';

  @override
  String get securityConfirmOpenSecuritySettings =>
      'Confirme para abrir as definições de Segurança';

  @override
  String get securitySetPin => 'Definir PIN';

  @override
  String securityChooseDigitPin(int min, int max) {
    return 'Escolha um PIN de $min a $max dígitos';
  }

  @override
  String securityPinFormatError(int min, int max) {
    return 'O PIN deve ter entre $min e $max dígitos.';
  }

  @override
  String get securityConfirmPin => 'Confirmar PIN';

  @override
  String get securityReenterPin => 'Introduza novamente o PIN';

  @override
  String get securityPinsDoNotMatch =>
      'Os PINs não correspondem. Tente novamente.';

  @override
  String get securityPinUpdated => 'PIN atualizado.';

  @override
  String get securityConfirmTurnOffAppLock =>
      'Confirme para desativar o bloqueio da aplicação';

  @override
  String get securityConfirmCurrentPinChange =>
      'Confirme o PIN atual para o alterar';

  @override
  String get securityBiometricsUnavailableDevice =>
      'A biometria não está disponível neste dispositivo.';

  @override
  String get securityConfirmEnableBiometricUnlock =>
      'Confirme para ativar o desbloqueio biométrico';

  @override
  String get securityBiometricVerificationFailed =>
      'A verificação biométrica falhou.';

  @override
  String get securityTitle => 'Segurança';

  @override
  String get securityAppLock => 'Bloqueio da aplicação';

  @override
  String get securityEnableAppLock => 'Ativar bloqueio da aplicação';

  @override
  String get securityEnableAppLockDescription =>
      'Exigir um PIN (e biometria opcional) para abrir o HomeVault.';

  @override
  String get securityChangePin => 'Alterar PIN';

  @override
  String get securityRemovePinAppLock => 'Remover PIN e bloqueio da aplicação';

  @override
  String get securityBiometricUnlock => 'Desbloqueio biométrico';

  @override
  String get securityAutoLock => 'Bloqueio automático';

  @override
  String get securityLockOnAppStart => 'Bloquear ao iniciar a aplicação';

  @override
  String get securityLockWhenSentBackground =>
      'Bloquear quando enviada para segundo plano';

  @override
  String get securityLockWhenSentBackgroundDescription =>
      'Bloqueia após o tempo de bloqueio automático em segundo plano.';

  @override
  String get securityRequireUnlockFor => 'Exigir desbloqueio para';

  @override
  String get securityBackupRestore => 'Cópia de segurança e restauro';

  @override
  String get securityExport => 'Exportar';

  @override
  String get securityOpeningSecuritySettings => 'Abrir definições de Segurança';

  @override
  String get securityBackupPassword => 'Palavra-passe da cópia de segurança';

  @override
  String get securityBackupPasswordInfo =>
      'O PIN da aplicação e a palavra-passe da cópia de segurança são coisas diferentes.\n\n• O PIN desbloqueia a aplicação neste dispositivo.\n• A palavra-passe da cópia de segurança encripta os ficheiros .hvbackup.\n\nO HomeVault não armazena a palavra-passe da cópia de segurança. As cópias de segurança automáticas encriptadas só podem ser executadas enquanto a palavra-passe da cópia de segurança estiver disponível durante a sessão atual da aplicação. Uma futura opção de chave segura poderá permitir cópias de segurança em segundo plano através do armazenamento seguro do Android.';

  @override
  String get securityPrivacyInfo =>
      'A segurança do HomeVault destina-se à privacidade pessoal e familiar, não a utilização empresarial de alta segurança. Se se esquecer do PIN, pode repor o bloqueio da aplicação a partir do ecrã de bloqueio — os dados do inventário nunca são eliminados. Guarde as palavras-passe das cópias de segurança num local seguro.';

  @override
  String get securityBiometricNotSupported =>
      'Não suportado neste dispositivo.';

  @override
  String get securityNoBiometricsEnrolled =>
      'Não há biometria registada. Adicione uma impressão digital/rosto nas definições do dispositivo.';

  @override
  String get securityBiometricUnlockDescription =>
      'Utilize a impressão digital ou o rosto para desbloquear, com PIN como alternativa.';

  @override
  String get securityStatus => 'Estado de segurança';

  @override
  String get securityPinConfigured => 'PIN configurado';

  @override
  String get securityBiometrics => 'Biometria';

  @override
  String get securityUnavailable => 'Indisponível';

  @override
  String get securityEnabled => 'Ativado';

  @override
  String get securityAvailable => 'Disponível';

  @override
  String get securityAutoLockTimeout => 'Tempo de bloqueio automático';

  @override
  String get securityImmediately => 'Imediatamente';

  @override
  String securitySeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      one: '1 segundo',
    );
    return '$_temp0';
  }

  @override
  String securityMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String driveConnectedAs(Object email) {
    return 'Ligado como $email';
  }

  @override
  String get driveDisconnectTitle => 'Desligar o Google Drive?';

  @override
  String get driveDisconnectMessage =>
      'O HomeVault vai terminar a sessão desta conta Google. Os seus dados locais e os ficheiros encriptados já existentes no Drive não serão afetados.';

  @override
  String get driveDisconnect => 'Desligar';

  @override
  String get driveDisconnected => 'Desligado';

  @override
  String get driveFolderIdNotFound =>
      'Não foi possível encontrar um ID de pasta nesse texto. Cole a ligação da pasta ou apenas o ID.';

  @override
  String get driveConfigureFolderFirst => 'Configure primeiro uma pasta.';

  @override
  String get driveFolderAccessVerified => 'Acesso à pasta verificado';

  @override
  String get driveMakePublisherTitle => 'Tornar este dispositivo o publicador?';

  @override
  String get driveMakePublisherMessage =>
      'Apenas um dispositivo deve publicar a cópia de segurança oficial de cada vez. Os outros dispositivos continuam a poder transferir e importar a cópia de segurança mais recente.';

  @override
  String get driveMakePublisher => 'Tornar publicador';

  @override
  String get driveConfirmUploadBackup =>
      'Confirme para carregar uma cópia de segurança para o Drive';

  @override
  String get driveBackupPasswordTitle => 'Palavra-passe da cópia de segurança';

  @override
  String get driveBackupPasswordUploadMessage =>
      'Esta palavra-passe encripta a cópia de segurança antes de ser carregada. O HomeVault não a guarda.';

  @override
  String driveUploadedFile(Object fileName) {
    return '$fileName carregado';
  }

  @override
  String get driveFileIdCopied => 'ID do ficheiro copiado';

  @override
  String get driveDiagnosticsCopied => 'Diagnóstico copiado';

  @override
  String get driveDiagnosticsShareSubject =>
      'Diagnóstico do Drive do HomeVault';

  @override
  String driveShareFailed(Object error) {
    return 'A partilha falhou: $error';
  }

  @override
  String get driveDeleteRemoteFileTitle => 'Eliminar ficheiro remoto?';

  @override
  String driveDeleteOfficialBackupMessage(Object fileName) {
    return 'Esta é a cópia de segurança oficial mais recente. Eliminá-la do Drive não pode ser anulado. Os outros dispositivos deixarão de poder transferi-la.\n\n$fileName';
  }

  @override
  String driveDeleteRemoteBackupMessage(Object fileName) {
    return 'Isto elimina permanentemente o ficheiro do Google Drive.\n\n$fileName';
  }

  @override
  String get driveDeletedFromDrive => 'Eliminado do Drive';

  @override
  String get driveGoogleDriveFolderTitle => 'Pasta do Google Drive';

  @override
  String get driveFolderPromptMessage =>
      'Cole uma ligação de pasta do Drive ou o respetivo ID. A partir do URL da pasta, pode copiar o endereço completo — o HomeVault extrai o ID por si.';

  @override
  String get driveFolderLinkOrIdLabel => 'Ligação ou ID da pasta';

  @override
  String get driveConfirmRebuildManifest =>
      'Confirme para reconstruir o manifesto remoto';

  @override
  String get driveRebuildRemoteManifestTitle => 'Reconstruir manifesto remoto?';

  @override
  String driveRebuildRemoteManifestMessage(Object fileName) {
    return 'Isto escreve um novo manifesto que aponta para:\n\n$fileName\n\nNenhuma cópia de segurança é desencriptada. A hora da cópia de segurança mais recente será aproximada. Use isto apenas se o manifesto estiver em falta ou corrompido.';
  }

  @override
  String get driveRebuild => 'Reconstruir';

  @override
  String get driveRemoteManifestRebuilt => 'Manifesto remoto reconstruído';

  @override
  String get driveClearedDriveError => 'Erro do Drive limpo';

  @override
  String get driveClearedCachedManifest => 'Manifesto em cache limpo';

  @override
  String get driveOperationRunningTryAgain =>
      'Está em curso uma operação do Drive. Tente novamente em breve.';

  @override
  String get driveResetConfigurationTitle => 'Repor configuração do Drive?';

  @override
  String get driveResetConfigurationMessage =>
      'Isto termina a sessão do Google Drive e limpa as definições locais do Drive (conta, pasta, estado em cache) NESTE dispositivo.\n\nNÃO elimina ficheiros no Google Drive nem elimina os seus dados de inventário locais.';

  @override
  String get driveReset => 'Repor';

  @override
  String get driveConfigurationReset => 'Configuração do Drive reposta';

  @override
  String get driveDiagnosticsTitle => 'Diagnóstico do Drive';

  @override
  String get driveStatusSection => 'Estado';

  @override
  String get driveCopy => 'Copiar';

  @override
  String get driveMaintenanceSection => 'Manutenção';

  @override
  String get driveClearDriveErrorTitle => 'Limpar erro do Drive';

  @override
  String get driveClearDriveErrorSubtitle =>
      'Descarta a última mensagem de erro guardada';

  @override
  String get driveClearCachedManifestTitle => 'Limpar manifesto em cache';

  @override
  String get driveClearCachedManifestSubtitle =>
      'Força uma nova leitura a partir do Drive';

  @override
  String get driveResetConfigurationTileTitle => 'Repor configuração do Drive';

  @override
  String get driveResetConfigurationTileSubtitle =>
      'Termina sessão e limpa as definições locais do Drive. Mantém ficheiros remotos e dados locais.';

  @override
  String get driveReadinessChecklistSection =>
      'Lista de verificação de prontidão';

  @override
  String get driveChecklistLocalInventory =>
      'Inventário local: casas, divisões e itens criados';

  @override
  String get driveChecklistPhotosAttachments =>
      'Fotografias e anexos adicionados a alguns itens';

  @override
  String get driveChecklistEncryptedBackup =>
      'Cópia de segurança encriptada criada e inspecionada';

  @override
  String get driveChecklistBackupRestore =>
      'Restauro da cópia de segurança (substituir e intercalar) testado';

  @override
  String get driveChecklistAppLock =>
      'Bloqueio da app com PIN e biometria verificado';

  @override
  String get driveChecklistDriveConnected =>
      'Google Drive ligado e pasta verificada';

  @override
  String get driveChecklistPublishedDownloaded =>
      'Cópia de segurança publicada e depois transferida/restaurada noutro dispositivo';

  @override
  String get driveChecklistConflictRetention =>
      'Conflito entre dois dispositivos e retenção de instantâneos verificados';

  @override
  String get driveChecklistOfflineCases =>
      'Casos sem ligação, palavra-passe errada e pasta inválida tratados';

  @override
  String get driveBeforeSharingWithFamily => 'Antes de partilhar com a família';

  @override
  String get driveSeeDocsFolder =>
      'Consulte a pasta docs/ para os guias completos de configuração e teste.';

  @override
  String get driveGoogleDriveTitle => 'Google Drive';

  @override
  String get driveDiagnosticsTooltip => 'Diagnóstico';

  @override
  String get driveAccountSection => 'Conta';

  @override
  String get driveConnected => 'Ligado';

  @override
  String get driveNotConnected => 'Não ligado';

  @override
  String get driveSignInToUseSync =>
      'Inicie sessão para usar a sincronização com o Google Drive';

  @override
  String get driveConnectGoogleDrive => 'Ligar Google Drive';

  @override
  String driveFolderVerifiedAt(Object date) {
    return 'Verificada · $date';
  }

  @override
  String get driveFolderConfiguredNotVerified => 'Configurada (não verificada)';

  @override
  String get driveFolderSection => 'Pasta do Drive';

  @override
  String get driveHomeVaultFolder => 'Pasta HomeVault';

  @override
  String driveFolderSubtitleWithId(Object status, Object folderId) {
    return '$status\nID: $folderId';
  }

  @override
  String get driveEnterFolderId => 'Introduzir ID da pasta';

  @override
  String get driveUseHomeVaultFolder => 'Usar pasta HomeVault';

  @override
  String get driveVerifyAccess => 'Verificar acesso';

  @override
  String get drivePublisherDeviceSection => 'Dispositivo publicador';

  @override
  String get driveThisDeviceCanPublish =>
      'Este dispositivo pode publicar no Drive';

  @override
  String get driveOnlyOnePublisher =>
      'Apenas um dispositivo deve publicar a cópia de segurança oficial de cada vez.';

  @override
  String get driveSyncSection => 'Sincronização';

  @override
  String get driveCouldNotReadRemoteState =>
      'Não foi possível ler o estado remoto';

  @override
  String driveLastError(Object error) {
    return 'Último erro: $error';
  }

  @override
  String get driveFolderNotConfigured => 'Pasta não configurada';

  @override
  String get driveFolderNotVerified => 'Pasta não verificada';

  @override
  String get driveStatusUpToDate => 'Atualizado';

  @override
  String get drivePendingLocalChanges => 'Alterações locais pendentes';

  @override
  String get driveRemoteBackupNewer =>
      'A cópia de segurança remota é mais recente';

  @override
  String get driveLocalDataNewer => 'Os dados locais são mais recentes';

  @override
  String get driveRemoteManifestInvalidTitle => 'O manifesto remoto é inválido';

  @override
  String driveInvalidManifestMessage(Object reason) {
    return '$reason Pode reconstruí-lo a partir de um dos ficheiros de cópia de segurança abaixo.';
  }

  @override
  String get driveNoManifestTitle => 'Não há manifesto nesta pasta';

  @override
  String get driveNoManifestMessage =>
      'Esta pasta contém cópias de segurança do HomeVault, mas não contém manifesto. Pode reconstruir um a partir de um ficheiro de cópia de segurança abaixo.';

  @override
  String get driveNoOfficialBackupYet =>
      'Ainda não há cópia de segurança oficial no Drive';

  @override
  String driveLatestBackupAt(Object date) {
    return 'Cópia de segurança mais recente $date';
  }

  @override
  String driveLatestBackupWithPublisher(Object date, Object publisher) {
    return 'Cópia de segurança mais recente $date\nPublicador: $publisher';
  }

  @override
  String get driveRemoteNewerHint =>
      'A cópia de segurança remota é mais recente do que o seu último carregamento. Restaure-a ou publique na mesma para assumir como publicador.';

  @override
  String get driveUploadBackup => 'Carregar cópia de segurança';

  @override
  String get driveRestoreLatest => 'Restaurar a mais recente';

  @override
  String get driveNoBackupsFound =>
      'Não foram encontradas cópias de segurança do HomeVault nesta pasta.';

  @override
  String get driveOfficialBackupsGroup => 'Cópias de segurança oficiais';

  @override
  String get driveSnapshotsGroup => 'Instantâneos';

  @override
  String get driveManualBackupsGroup => 'Cópias de segurança manuais';

  @override
  String get driveOtherHomeVaultFilesGroup => 'Outros ficheiros do HomeVault';

  @override
  String get driveManifestReasonInvalidJson =>
      'O ficheiro de manifesto não é JSON válido.';

  @override
  String get driveManifestReasonWrongAppName =>
      'O manifesto não pertence ao HomeVault.';

  @override
  String get driveManifestReasonMissingWorkspaceId =>
      'O manifesto não tem o identificador do espaço de trabalho.';

  @override
  String get driveRebuildManifest => 'Reconstruir manifesto';

  @override
  String get driveChooseLatestOfficialBackup =>
      'Escolha a cópia de segurança oficial mais recente';

  @override
  String get driveInManifestSuffix => ' · no manifesto';

  @override
  String get driveLatestBadge => 'Mais recente';

  @override
  String get driveInspect => 'Inspecionar';

  @override
  String get driveRestore => 'Restaurar';

  @override
  String get driveCopyFileId => 'Copiar ID do ficheiro';

  @override
  String get driveDeleteFromDrive => 'Eliminar do Drive';

  @override
  String get driveAboutSyncTitle => 'Sobre a sincronização com o Drive';

  @override
  String get driveAboutSyncMessage =>
      'O Google Drive guarda ficheiros de cópia de segurança encriptados do HomeVault. A palavra-passe da cópia de segurança é necessária para os ler ou restaurar, e é separada do PIN da app.\n\nPor predefinição, o HomeVault não guarda a palavra-passe da cópia de segurança. Qualquer pessoa com acesso à pasta do Drive pode ver os ficheiros encriptados, mas não pode lê-los sem a palavra-passe.';

  @override
  String get syncStatusUnavailable => 'Estado de sincronização indisponível';

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncStatusUpToDate => 'Atualizado';

  @override
  String get syncStatusPendingChanges => 'Alterações pendentes';

  @override
  String get syncStatusSyncing => 'A sincronizar…';

  @override
  String get syncStatusSyncError => 'Erro de sincronização';

  @override
  String get syncStatusManualMode => 'Modo manual';

  @override
  String syncLastBackupAt(Object date) {
    return 'Última cópia de segurança $date';
  }

  @override
  String get syncChangesSinceLastBackup =>
      'Alterações desde a última cópia de segurança';

  @override
  String get syncLocalOnlyManualSync => 'Apenas local · sincronização manual';

  @override
  String get syncBackupPasswordTitle => 'Palavra-passe da cópia de segurança';

  @override
  String get syncBackupPasswordMessage =>
      'A sincronização cria um artefacto de cópia de segurança encriptado.';

  @override
  String get syncArtifactCreated => 'Artefacto de sincronização criado';

  @override
  String syncFailedWithError(Object error) {
    return 'A sincronização falhou: $error';
  }

  @override
  String homesRoomItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
      zero: 'Sem itens',
    );
    return '$_temp0';
  }

  @override
  String get homesExportToPdf => 'Exportar para PDF';

  @override
  String get roomsExportToPdf => 'Exportar para PDF';

  @override
  String get exportPrintFile => 'Imprimir';

  @override
  String get pdfDocTitle => 'Relatório de Inventário';

  @override
  String pdfGeneratedOn(String date) {
    return 'Gerado em $date';
  }

  @override
  String get pdfHomeLabel => 'Casa';

  @override
  String get pdfRoomLabel => 'Divisão';

  @override
  String get pdfFloorLabel => 'Piso';

  @override
  String get pdfSummaryRooms => 'Divisões';

  @override
  String get pdfSummaryItems => 'Itens';

  @override
  String get pdfSummaryValue => 'Valor estimado';

  @override
  String get pdfColItem => 'Item';

  @override
  String get pdfColCategory => 'Categoria';

  @override
  String get pdfColQty => 'Qtd';

  @override
  String get pdfColCondition => 'Estado';

  @override
  String get pdfColBrandModel => 'Marca / Modelo';

  @override
  String get pdfColValue => 'Valor';

  @override
  String pdfRoomItemsValue(int count, String value) {
    return '$count item(s) · $value';
  }

  @override
  String get pdfNoItemsInRoom => 'Sem itens nesta divisão.';

  @override
  String pdfPageOf(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String pdfConfidentialFooter(String app) {
    return '$app · Inventário pessoal · Manter confidencial';
  }

  @override
  String get sharedIcon => 'Ícone';

  @override
  String dashboardVehicleReminders(int count) {
    return 'Lembretes de veículos ($count)';
  }

  @override
  String get dashboardNoVehicleReminders =>
      'Sem lembretes de veículos para breve';

  @override
  String get vehicleReminderInsurance => 'Validade do seguro';

  @override
  String get vehicleReminderInspection => 'Inspeção (IPO)';

  @override
  String get vehicleReminderMaintenance => 'Próxima manutenção';

  @override
  String reminderOverdue(int count) {
    return 'Atrasado ${count}d';
  }

  @override
  String get reminderDueToday => 'Vence hoje';

  @override
  String reminderDueInDays(int count) {
    return 'Em ${count}d';
  }

  @override
  String get vehicleCategoryName => 'Veículos';

  @override
  String get vehicleFieldPlate => 'Matrícula';

  @override
  String get vehicleFieldVin => 'VIN / Quadro';

  @override
  String get vehicleFieldMileage => 'Quilometragem (km)';

  @override
  String get vehicleFieldFuel => 'Combustível';

  @override
  String get vehicleFieldRegistrationDate => 'Data de matrícula';

  @override
  String get vehicleFieldInsuranceExpiry => 'Validade do seguro';

  @override
  String get vehicleFieldInspection => 'Inspeção (IPO)';

  @override
  String get vehicleFieldMaintenance => 'Próxima manutenção';

  @override
  String get vehicleFuelPetrol => 'Gasolina';

  @override
  String get vehicleFuelDiesel => 'Gasóleo';

  @override
  String get vehicleFuelElectric => 'Elétrico';

  @override
  String get vehicleFuelHybrid => 'Híbrido';

  @override
  String get vehicleFuelHydrogen => 'Hidrogénio';

  @override
  String get vehicleFuelMixture => 'Mistura';

  @override
  String get vehicleFuelLpg => 'GPL';

  @override
  String get vehicleFuelOther => 'Outro';

  @override
  String get seedCatFurniture => 'Mobília';

  @override
  String get seedCatAppliances => 'Eletrodomésticos';

  @override
  String get seedCatElectronics => 'Eletrónica';

  @override
  String get seedCatTools => 'Ferramentas';

  @override
  String get seedCatDecoration => 'Decoração';

  @override
  String get seedCatKitchen => 'Cozinha';

  @override
  String get seedCatClothing => 'Roupa e Têxteis';

  @override
  String get seedCatDocuments => 'Documentos';

  @override
  String get seedCatGarden => 'Jardim';

  @override
  String get seedCatSports => 'Equipamento Desportivo';

  @override
  String get seedCatToys => 'Brinquedos';

  @override
  String get seedCatOther => 'Outro';

  @override
  String get seedSubSofa => 'Sofá';

  @override
  String get seedSubTable => 'Mesa';

  @override
  String get seedSubChair => 'Cadeira';

  @override
  String get seedSubBed => 'Cama';

  @override
  String get seedSubWardrobe => 'Guarda-roupa';

  @override
  String get seedSubRefrigerator => 'Frigorífico';

  @override
  String get seedSubWashingMachine => 'Máquina de Lavar Roupa';

  @override
  String get seedSubDishwasher => 'Máquina de Lavar Loiça';

  @override
  String get seedSubMicrowave => 'Micro-ondas';

  @override
  String get seedSubCoffeeMachine => 'Máquina de Café';

  @override
  String get seedSubTelevision => 'Televisão';

  @override
  String get seedSubComputer => 'Computador';

  @override
  String get seedSubRouter => 'Router';

  @override
  String get seedSubConsole => 'Consola';

  @override
  String get seedSubSpeaker => 'Coluna';

  @override
  String get seedSubDrill => 'Berbequim';

  @override
  String get seedSubScrewdriver => 'Chave de Fendas';

  @override
  String get seedSubHammer => 'Martelo';

  @override
  String get seedSubSaw => 'Serra';

  @override
  String get seedSubMeasuringTool => 'Ferramenta de Medição';

  @override
  String get seedSubVehLightPassenger => 'Ligeiro de passageiros';

  @override
  String get seedSubVehLightGoods => 'Ligeiro de mercadorias';

  @override
  String get seedSubVehLightMixed => 'Ligeiro misto';

  @override
  String get seedSubVehMotorcycle => 'Motociclo';

  @override
  String get seedSubVehBicycle => 'Bicicleta';

  @override
  String get seedSubVehHeavyGoods => 'Pesado de mercadorias';

  @override
  String get seedSubVehHeavyPassenger => 'Pesado de passageiros';

  @override
  String get seedSubVehTrailer => 'Reboque';

  @override
  String get seedSubVehCaravan => 'Roulote';

  @override
  String get seedSubVehUtilityTrailer => 'Atrelado';

  @override
  String get seedSubVehScooter => 'Trotinete';

  @override
  String get seedSubVehQuadricycle => 'Quadriciclo';

  @override
  String get seedSubVehTricycle => 'Triciclo';

  @override
  String get settingsNotifications => 'Notificações';

  @override
  String get settingsVehicleNotif => 'Notificações de lembretes de veículos';

  @override
  String get settingsVehicleNotifSubtitle =>
      'Avisar sobre inspeção (IPO), seguro e manutenção mesmo com a aplicação fechada';

  @override
  String get vehicleNotifChannelName => 'Lembretes de veículos';

  @override
  String get vehicleNotifChannelDescription =>
      'Lembretes de inspeção (IPO), seguro e manutenção de veículos';

  @override
  String vehicleNotifBodyToday(String date) {
    return 'Vence hoje ($date)';
  }

  @override
  String vehicleNotifBodyTomorrow(String date) {
    return 'Vence amanhã ($date)';
  }

  @override
  String vehicleNotifBodyInDays(int days, String date) {
    return 'Vence dentro de $days dias ($date)';
  }
}
