import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'catalogo_administrativo_model.dart';
export 'catalogo_administrativo_model.dart';

/// Catálogo de servicios para la cuenta administradora de CADISA.
class CatalogoAdministrativoWidget extends StatefulWidget {
  const CatalogoAdministrativoWidget({super.key});

  static String routeName = 'CatalogoAdministrativo';
  static String routePath = '/catalogoAdministrativo';

  @override
  State<CatalogoAdministrativoWidget> createState() =>
      _CatalogoAdministrativoWidgetState();
}

class _CatalogoAdministrativoWidgetState
    extends State<CatalogoAdministrativoWidget> {
  late CatalogoAdministrativoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CatalogoAdministrativoModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: SafeArea(
          top: true,
          child: Container(
            child: custom_widgets.CatalogoAdministrativoCadisa(),
          ),
        ),
      ),
    );
  }
}
