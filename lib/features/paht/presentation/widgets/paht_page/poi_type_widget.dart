
import 'package:citizen_app/features/common/widgets/buttons/primary_button.dart';
import 'package:citizen_app/features/home/presentation/pages/home_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const SIZE_ICON = 20.0;

class PoiTypeWidget extends StatefulWidget {
  final ScrollController? scrollController;
  final StopScrollController? stopScrollController;
  final Function(String)? onChange;
  final String? initialValue;

  PoiTypeWidget(
      {Key? key,
      this.scrollController,
      this.stopScrollController,
      this.onChange,
      this.initialValue})
      : super(key: key);

  @override
  _PoiTypeWidgetState createState() => _PoiTypeWidgetState();
}

class _PoiTypeWidgetState extends State<PoiTypeWidget>
    implements OnButtonClickListener {
  // ignore: unused_field
  late FocusNode _focusNode;
  TextEditingController? textEditingController;

  @override
  void initState() {
    super.initState();
    textEditingController = new TextEditingController();
    _focusNode = new FocusNode();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox();
  }

  @override
  onClick(String id) {
  }
}
