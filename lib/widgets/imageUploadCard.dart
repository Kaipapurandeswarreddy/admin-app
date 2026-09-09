import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'landscapeZoomableImage.dart';

class ImageUploadCard extends StatefulWidget {
  const ImageUploadCard({
    super.key,
    required this.title,
    this.image,
    this.imageUrl,
    required this.onImageUpdate,
    this.hint,
  });

  final String title;
  final Uint8List? image;
  final String? imageUrl;
  final String? hint;
  final Function(Uint8List bytes) onImageUpdate;

  @override
  State<ImageUploadCard> createState() => _ImageUploadCardState();
}

class _ImageUploadCardState extends State<ImageUploadCard> {
  bool isExpanded = false;
  bool isImageSelected = false;
  Uint8List? image;
  String? imageUrl;

  @override
  void initState() {
    super.initState();
    image = widget.image;
    imageUrl = widget.imageUrl;
    if ((image != null && image!.isNotEmpty) || (imageUrl != null && imageUrl!.isNotEmpty)) {
      isImageSelected = true;
    }
  }

  @override
  void didUpdateWidget(covariant ImageUploadCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image || oldWidget.imageUrl != widget.imageUrl) {
      setState(() {
        image = widget.image;
        imageUrl = widget.imageUrl;
        if ((image != null && image!.isNotEmpty) || (imageUrl != null && imageUrl!.isNotEmpty)) {
          isImageSelected = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Color(0xfff2f2f2),
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 50.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: isImageSelected ? context.theme.colorScheme.primary : Colors.grey, width: 8.w),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: isImageSelected
                    ? Row(
                        children: [
                          Text(
                            widget.title,
                            style: context.textTheme.titleMedium,
                          ),
                          Spacer(),
                          IconButton(
                            onPressed: () => setState(() {
                              isExpanded = false;
                              isImageSelected = false;
                              image = null;
                              imageUrl = null;
                            }),
                            icon: Icon(Icons.delete_outline, color: Colors.red),
                          ),
                          isExpanded
                              ? IconButton(
                                  onPressed: () => setState(() {
                                    isExpanded = false;
                                  }),
                                  icon: Icon(Icons.arrow_drop_up, color: Colors.red),
                                )
                              : IconButton(
                                  onPressed: () => setState(() {
                                    isExpanded = true;
                                  }),
                                  icon: Icon(Icons.arrow_drop_down, color: Colors.red),
                                ),
                        ],
                      )
                    : Row(
                        children: [
                          Text(
                            widget.title,
                            style: context.textTheme.titleMedium,
                          ),
                          Spacer(),
                          IconButton(
                            onPressed: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
                              if (picked != null) {
                                final bytes = await picked.readAsBytes();
                                widget.onImageUpdate(bytes);
                                setState(() {
                                  image = bytes;
                                  imageUrl = null;
                                  isImageSelected = true;
                                });
                              }
                            },
                            icon: Icon(Icons.camera_alt),
                          ),
                          IconButton(
                            onPressed: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
                              if (picked != null) {
                                final bytes = await picked.readAsBytes();
                                widget.onImageUpdate(bytes);
                                setState(() {
                                  image = bytes;
                                  imageUrl = null;
                                  isImageSelected = true;
                                });
                              }
                            },
                            icon: Icon(Icons.image_outlined),
                          ),
                        ],
                      ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeIn,
                child: SizedBox(
                  height: isExpanded ? 700.h : 0,
                  child: Center(
                    child: (image != null && image!.isNotEmpty) || (imageUrl != null && imageUrl!.isNotEmpty)
                        ? LandscapeZoomableImage(data: image, imageUrl: imageUrl, height: 600.h)
                        : SizedBox(),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        if (widget.hint != null && !isImageSelected)
          Padding(
            padding: EdgeInsets.only(left: 30.w),
            child: Text(widget.hint!, style: context.textTheme.labelSmall),
          ),
      ],
    );
  }
}
