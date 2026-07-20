import 'dart:io';
import 'package:citizen_app/features/common/widgets/buttons/primary_button.dart';

// import 'dart:async';
import 'package:citizen_app/core/resources/resources.dart';
import 'package:citizen_app/features/common/widgets/widgets.dart';
import 'package:flutter/material.dart';
//import 'package:webview_flutter/webview_flutter.dart';

// import 'package:flutter_webview_plugin/flutter_webview_plugin.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';
import 'package:share_plus/share_plus.dart';

// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
import 'package:citizen_app/features/paht/data/models/models.dart';

//import 'package:multi_image_picker/multi_image_picker.dart';

class WebViewPage extends StatefulWidget {
  WebViewPage({Key? key, required this.title, required this.link, this.model})
      : super(key: key);
  final String title;
  final String link;
  final PahtModel? model;

  @override
  _WebViewPageState createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage>
    implements OnButtonClickListener {
  bool isLoading = true;
  bool downloading = true;
  String downloadingStr = "No data";
  double download = 0.0;
  late File f;

  // FlutterWebviewPlugin flutterWebViewPlugin = FlutterWebviewPlugin();
  // double lineProgress = 0.0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // flutterWebViewPlugin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BaseLayoutWidget(
        borderRadiusContent: 0,
        title: 'Bảng báo giá',
        body: Stack(
          children: [
            isLoading
                ? LinearProgressIndicator(
                    backgroundColor: Colors.grey[300],
                    // value: progress == 1.0 ? 0 : progress,
                    valueColor:
                        new AlwaysStoppedAnimation<Color>(PRIMARY_COLOR),
                  )
                : SizedBox(),
            PDF().cachedFromUrl(widget.link,
                placeholder: (progress) => Center(child: Text('$progress %')),
                errorWidget: (error) => Center(child: Text(error.toString())),
                whenDone: (value) => {
                      // if (value != null) {
                      //   Fluttertoast.showToast(msg: value)
                      // }
                    }),
            widget.model?.isInvalid != null && (widget.model?.isInvalid ?? false)
                ? SizedBox()
                : Positioned.fill(
                    child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: PrimaryButton(
                              label: 'Chia sẻ', ctx: this, id: 'share_btn'),
                        ))),
            widget.model?.isInvalid != null && (widget.model?.isInvalid ?? false)
                ? Positioned(
                    child: Container(
                      height: MediaQuery.of(context).size.height,
                      width: MediaQuery.of(context).size.width,
                      child: Image.asset(
                        IMAGE_ASSETS_PATH + 'huy_bg2.png',
                        fit: BoxFit.cover,
                        // height: 120,
                      ),
                    ),
                    // Align(
                    //     alignment: Alignment.center,
                    //     child:
                    //     Padding(
                    //       //padding: const EdgeInsets.only(bottom: 150.0),
                    //       child: Transform.rotate(
                    //         //angle: -math.pi / 4,
                    //         child: Text(
                    //           'HỦY   BÁO   GIÁ',
                    //           style: GoogleFonts.inter(
                    //               fontSize: 30,
                    //               color: Colors.red.withOpacity(0.5),
                    //               fontWeight: FontWeight.bold),
                    //         ),
                    //       ),
                    //     )),
                  )
                : SizedBox(),
          ],
        ),
      ),
    );
  }

  void saveImage(String value) async {
    //   Dio dio=Dio();
    //   var dir=await getApplicationDocumentsDirectory();
    //   f=File("${dir.path}/myimagepath.jpg");
    //   String fileName=widget.link.substring(widget.link.lastIndexOf("/")+1);
    //   dio.download(widget.link, "${dir.path}/$fileName",onReceiveProgress: (rec,total){
    //     setState(() {
    //       downloading=true;
    //       download=(rec/total)*100;
    //       print(fileName);
    //       downloadingStr="Downloading Image : "+(download).toStringAsFixed(0);
    //     });
    // });
  }


  @override
  onClick(String id) async {
    if (id == 'share_btn') {
      await Share.share(widget.link);
    }
  }
}
