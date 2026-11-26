import 'package:flutter/widgets.dart';
import 'package:projetojm/state/receitas_controller.dart';

/// Expõe o [ReceitasController] para toda a árvore (inclusive rotas empurradas).
class ReceitasScope extends InheritedNotifier<ReceitasController> {
  const ReceitasScope({
    super.key,
    required ReceitasController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Para usar em build: a tela reconstrói quando o estado muda.
  static ReceitasController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<ReceitasScope>();
    assert(scope != null, 'ReceitasScope não encontrado');
    return scope!.notifier!;
  }

  /// Para usar em callbacks: não assina mudanças.
  static ReceitasController read(BuildContext context) {
    final scope =
        context.getInheritedWidgetOfExactType<ReceitasScope>();
    assert(scope != null, 'ReceitasScope não encontrado');
    return scope!.notifier!;
  }
}
