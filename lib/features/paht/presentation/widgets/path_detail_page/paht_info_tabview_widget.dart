import 'package:citizen_app/features/paht/data/models/product_model.dart';
import 'package:citizen_app/features/paht/data/models/tonkho_model.dart';
import 'package:flutter/material.dart';

import 'info_tabview_widgets/report_widget.dart';

class PahtInfoTabViewWidget extends StatefulWidget {
  final ProductModel? productModel;
  final TonKhoModel? tonKhoModel;
  final bool? isViewTonKho;
  PahtInfoTabViewWidget({Key? key, this.productModel, this.tonKhoModel, this.isViewTonKho = true})
      : super(key: key);

  @override
  _PahtInfoTabViewWidgetState createState() => _PahtInfoTabViewWidgetState();
}

class _PahtInfoTabViewWidgetState extends State<PahtInfoTabViewWidget> {
  @override
  Widget build(BuildContext context) {
    //if (state is DetailedPahtSuccess) {
    return Container(
      color: Color.fromARGB(153, 250, 245, 232),
      child: NotificationListener<OverscrollIndicatorNotification>(
        onNotification: (OverscrollIndicatorNotification overscroll) {
          overscroll.disallowIndicator();
          return false;
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 16),
            Expanded(
              child: ReportWidget(
                productModel: widget.productModel!,
                tonKhoModel: widget.tonKhoModel,
                isViewTonKho: widget.isViewTonKho,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
