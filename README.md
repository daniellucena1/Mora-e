# Mora'e — Alarmy

Aplicativo de alarme Android com missão de QR code para garantir que você acorde de verdade.

## Sobre

Mora'e é um alarme inteligente que impede que você silencie o despertador sonambulamente. Para desativar o alarme, você precisa levantar e escanear um QR code previamente cadastrado — seja na geladeira, no banheiro ou em qualquer lugar que te force a sair da cama.

## Funcionalidades

- Criação de alarmes com horário, label e dias de repetição
- Cadastro de QR code por alarme (missão de desligamento)
- Tela de alarme tocando em tela cheia, inclusive com a tela bloqueada
- Volume travado no máximo durante o toque
- Leitura de QR code para desativar o alarme
- Listagem de alarmes com próximo horário e contagem regressiva
- Ativar/desativar alarmes individualmente

## Arquitetura

```
lib/
├── core/
│   ├── models/          # AlarmModel (dados do alarme)
│   ├── providers/       # AlarmProvider (estado global)
│   ├── services/        # AlarmService, StorageService, PermissionService
│   └── theme/           # Cores e tema do app
├── features/
│   ├── alarms/          # Tela principal com lista de alarmes
│   ├── create_alarm/    # Criação e edição de alarme
│   ├── alarm_ringing/   # Tela de alarme tocando
│   └── scan/            # Scanner de QR code
├── shared/
│   └── widgets/         # Componentes compartilhados
├── app.dart             # Roteamento e configuração do app
└── main.dart            # Ponto de entrada
```

**Padrões utilizados:**
- State management com `Provider` + `ChangeNotifier`
- Service layer separado da UI
- Persistência local com `SharedPreferences`
- Roteamento por named routes com `navigatorKey` global

## Stack e Dependências

| Pacote | Versão | Uso |
|--------|--------|-----|
| `alarm` | ^4.0.2 | Agendamento nativo de alarmes |
| `mobile_scanner` | ^5.2.3 | Leitura de QR code via câmera |
| `provider` | ^6.1.2 | Gerenciamento de estado |
| `shared_preferences` | ^2.3.2 | Persistência local |
| `uuid` | ^4.5.1 | IDs únicos para cada alarme |
| `permission_handler` | ^11.3.1 | Permissões em tempo de execução |
| `intl` | ^0.20.2 | Formatação de datas e horas |

## Permissões Android

```xml
CAMERA                     <!-- Escanear QR code -->
SCHEDULE_EXACT_ALARM       <!-- Alarme no horário exato -->
USE_EXACT_ALARM
VIBRATE
POST_NOTIFICATIONS
USE_FULL_SCREEN_INTENT     <!-- Exibir na tela de bloqueio (Android 14+) -->
MODIFY_AUDIO_SETTINGS      <!-- Controle de volume -->
WAKE_LOCK
RECEIVE_BOOT_COMPLETED
```

## Como Rodar

**Pré-requisitos:** Flutter SDK e Android SDK instalados.

```bash
# Instalar dependências
flutter pub get

# Gerar ícones do launcher
flutter pub run flutter_launcher_icons

# Rodar no dispositivo/emulador
flutter run

# Build release
flutter build apk --release
```

O app é Android only. Requer um dispositivo físico ou emulador com câmera para testar o QR code.

## Fluxo Principal

1. **Criar alarme** — define horário, label, dias de repetição e escaneia o QR code de destino
2. **Alarme toca** — tela cheia abre automaticamente, inclusive com a tela bloqueada
3. **Desativar** — usuário precisa ir até o QR code cadastrado e escaneá-lo para silenciar

## Modelo de Dados

```dart
AlarmModel {
  id: String             // UUID
  time: TimeOfDay        // Horário do alarme
  label: String          // Nome/descrição
  repeatDays: List<bool> // [Dom, Seg, Ter, Qua, Qui, Sex, Sáb]
  isEnabled: bool
  qrCode: String         // Valor do QR code para desativar
}
```

## Telas

| Rota | Tela | Descrição |
|------|------|-----------|
| `/` | AlarmsScreen | Lista de alarmes e próximo horário |
| `/create` | CreateAlarmScreen | Criar ou editar alarme |
| `/ringing` | AlarmRingingScreen | Alarme tocando (tela cheia) |
| `/scan` | ScanScreen | Scanner de QR code |
