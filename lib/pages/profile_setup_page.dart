import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nema/widgets/auth/auth_submit_button.dart';
import 'package:nema/widgets/auth/auth_text_field.dart';
import 'package:remixicon/remixicon.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileSetupPage extends StatefulWidget {
  const new({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  TextEditingController nameController = TextEditingController();
  TextEditingController usernameController = TextEditingController();

  bool loading = false;

  Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: EdgeInsetsGeometry.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "profile setup",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    "some extra details",
                    style: TextStyle(
                      fontSize: 20,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Align(
                alignment: AlignmentGeometry.center,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      foregroundImage: imageBytes != null
                          ? MemoryImage(imageBytes!)
                          : null,
                    ),
                    Positioned(
                      top: 48,
                      left: 48,
                      child: IconButton(
                        onPressed: () async {
                          final picker = ImagePicker();

                          final XFile? image = await picker.pickImage(
                            source: ImageSource.gallery,
                          );

                          if (image != null && context.mounted) {
                            CroppedFile? croppedFile = await ImageCropper()
                                .cropImage(
                                  sourcePath: image.path,
                                  aspectRatio: CropAspectRatio(
                                    ratioX: 1,
                                    ratioY: 1,
                                  ),
                                  uiSettings: [
                                    AndroidUiSettings(
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .surface,
                                      toolbarTitle: 'Crop Image',
                                      toolbarColor: Theme.of(context)
                                          .colorScheme
                                          .surface,
                                      toolbarWidgetColor: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      activeControlsWidgetColor: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                      showCropGrid: true,
                                    ),
                                  ],
                                );

                            final Uint8List? croppedImageBytes =
                                await croppedFile?.readAsBytes();

                            setState(() {
                              imageBytes = croppedImageBytes;
                            });
                          }
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainer,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ),
                        iconSize: 18,
                        color: Theme.of(context).colorScheme.onSurface,
                        icon: Icon(Remix.gallery_line),
                      ),
                    ),
                  ],
                ),
              ),
              Form(
                key: formKey,
                child: Column(
                  spacing: 8,
                  children: [
                    AuthTextField(
                      labelText: "name",
                      controller: nameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "name can't be empty";
                        }

                        return null;
                      },
                    ),
                    AuthTextField(
                      labelText: "username",
                      controller: usernameController,
                      prefixIcon: Icon(RemixIcons.at_line),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "username can't be empty";
                        }

                        return null;
                      },
                    ),
                    AuthSubmitButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) {
                          return;
                        }

                        final SupabaseClient supabase =
                            Supabase.instance.client;

                        final User user = supabase.auth.currentUser!;

                        try {
                          setState(() {
                            loading = true;
                          });

                          if (imageBytes != null) {
                            final Uint8List compressedImageBytes =
                                await FlutterImageCompress.compressWithList(
                                  imageBytes!,
                                  quality: 50,
                                  format: CompressFormat.webp,
                                );

                            await supabase.storage
                                .from('profiles')
                                .uploadBinary(
                                  '${user.id}.webp',
                                  compressedImageBytes,
                                );
                          }

                          await supabase
                              .from('profiles')
                              .update({
                                'name': nameController.text.trim(),
                                'username': usernameController.text.trim(),
                                'profile_setup': true,
                              })
                              .eq('user_id', user.id);

                          if (context.mounted) {
                            context.go('/');
                          }
                        } catch (e) {
                          debugPrint(e.toString());
                        } finally {
                          setState(() {
                            loading = false;
                          });
                        }
                      },
                      text: "continue",
                      loading: loading,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
