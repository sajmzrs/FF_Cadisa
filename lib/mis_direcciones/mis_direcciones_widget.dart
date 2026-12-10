import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'mis_direcciones_model.dart';
export 'mis_direcciones_model.dart';

/// Direcciones guardadas por el cliente para sus solicitudes.
class MisDireccionesWidget extends StatefulWidget {
  const MisDireccionesWidget({super.key});

  static String routeName = 'MisDirecciones';
  static String routePath = '/misDirecciones';

  @override
  State<MisDireccionesWidget> createState() => _MisDireccionesWidgetState();
}

class _MisDireccionesWidgetState extends State<MisDireccionesWidget> {
  late MisDireccionesModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MisDireccionesModel());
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
            child: custom_widgets.DireccionesCadisa(),
          ),
        ),
      ),
    );
  }
}
