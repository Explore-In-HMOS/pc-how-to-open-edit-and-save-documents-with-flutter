import { AbilityConstant, Want } from '@kit.AbilityKit';
import {
  FlutterAbility,
  FlutterEngine,
  MethodCall,
  MethodChannel,
  MethodResult
} from '@ohos/flutter_ohos';
import { GeneratedPluginRegistrant } from '../plugins/GeneratedPluginRegistrant';

const OPEN_WITH_CHANNEL = 'documents/open_with';

export default class EntryAbility extends FlutterAbility {
  private openWith: MethodChannel | null = null;
  // A cold start delivers the file before Dart listens, so Dart asks for it.
  private initialUri: string | null = null;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.initialUri = EntryAbility.fileUriOf(want);
    super.onCreate(want, launchParam);
  }

  onNewWant(want: Want, launchParams: AbilityConstant.LaunchParam): void {
    super.onNewWant(want, launchParams);
    const uri = EntryAbility.fileUriOf(want);
    if (uri !== null) {
      this.openWith?.invokeMethod('open', uri);
    }
  }

  configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine);
    GeneratedPluginRegistrant.registerWith(flutterEngine);
    this.openWith = new MethodChannel(flutterEngine.getDartExecutor(), OPEN_WITH_CHANNEL);
    this.openWith.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult) => {
        if (call.method === 'takeInitialUri') {
          result.success(this.initialUri);
          this.initialUri = null;
        } else {
          result.notImplemented();
        }
      }
    });
  }

  private static fileUriOf(want: Want): string | null {
    return want.uri !== undefined && want.uri.length > 0 ? want.uri : null;
  }
}
