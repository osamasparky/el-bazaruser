import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/settings/controller/settings_ctrl.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ContactUsView extends HookConsumerWidget {
  const ContactUsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(settingsProvider);

    final reloadConfig = useCallback(() => ref.read(settingsCtrlProvider.notifier).reload());
    final isLoggedIn = ref.watch(authCtrlProvider);
    final tr = context.tr;
    return Scaffold(
      appBar: KAppBar(
        leading: SquareButton.backButton(onPressed: () => context.pop()),
        title: Text(
          '${tr.support} & ${tr.contact}',
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: defaultPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (config == null)
                ErrorView.reload(tr.configLoadFailed, null, reloadConfig)
              else ...[
                const SizedBox(height: 20),
                if (isLoggedIn)
                  HelplineCard(
                    title: tr.helpline,
                    icon: Icons.support_agent_rounded,
                    onTap: () => RouteNames.supportTicket.pushNamed(context),
                    subTitle: tr.helpline_subtitle,
                  ),
                const SizedBox(height: 10),
                HiddenButton(
                  child: HelplineCard(
                    title: tr.location,
                    icon: Icons.location_on,
                    onTap: () => Clipper.copy(config.settings.address),
                    subTitle: config.settings.address,
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    tr.get_in_touch,
                    style: context.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    height: 2,
                    width: 200,
                    color: context.colors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ContactInfoCard(
                        onTap: () => URLHelper.call(config.settings.phone),
                        title: tr.phone,
                        subTitle: config.settings.phone,
                        icon: Icons.phone,
                      ),
                    ),
                    Expanded(
                      child: ContactInfoCard(
                        onTap: () => URLHelper.mail(config.settings.email),
                        title: tr.email,
                        subTitle: config.settings.email,
                        icon: Icons.email,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: config.socialContacts.length,
                  itemBuilder: (BuildContext context, int index) {
                    final icon = config.socialContacts[index];

                    final iconData = _socialIcon(icon.name);

                    return InkWell(
                      onTap: () => URLHelper.url(icon.url),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            child: Icon(
                              iconData,
                              size: 25,
                              color: context.colors.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            icon.name.titleCaseSingle,
                            style: context.textTheme.bodyLarge,
                          )
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 30),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class HelplineCard extends StatelessWidget {
  const HelplineCard({
    super.key,
    required this.title,
    required this.subTitle,
    required this.icon,
    required this.onTap,
  });
  final String title;
  final String subTitle;
  final IconData icon;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = context.colors.secondaryContainer.withOpacity(context.isDark ? 0.8 : 0.2);
    return InkWell(
      borderRadius: defaultRadius,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: defaultRadius,
          border: Border.all(width: 1.5, color: borderColor),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            const SizedBox(width: 20),
            CircleAvatar(
              radius: 30,
              child: Icon(
                icon,
                size: 35,
                color: context.colors.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: context.textTheme.titleLarge,
                  ),
                  Text(
                    subTitle,
                    style: context.textTheme.bodyLarge,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class ContactInfoCard extends StatelessWidget {
  const ContactInfoCard({
    super.key,
    required this.title,
    required this.subTitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subTitle;
  final IconData icon;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = context.colors.secondaryContainer.withOpacity(context.isDark ? 0.8 : 0.2);
    return Padding(
      padding: const EdgeInsets.only(top: 50),
      child: InkWell(
        borderRadius: defaultRadius,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: defaultRadius,
                border: Border.all(
                  width: 2,
                  color: borderColor,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(5, 40, 5, 20),
                child: Column(
                  children: [
                    Text(
                      title,
                      style: context.textTheme.titleLarge,
                    ),
                    Text(
                      subTitle,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: -30,
              right: 1,
              left: 1,
              child: CircleAvatar(
                radius: 30,
                child: Icon(
                  icon,
                  size: 35,
                  color: context.colors.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Built-in Material icons for the social networks the backend sends;
/// networks without a Material logo fall back to a globe.
IconData _socialIcon(String name) => switch (name.toLowerCase()) {
      'facebook' => Icons.facebook,
      'whatsapp' => Icons.chat,
      'telegram' => Icons.telegram,
      'tiktok' => Icons.tiktok,
      'snapchat' => Icons.snapchat,
      'discord' => Icons.discord,
      'reddit' => Icons.reddit,
      'google' => Icons.g_mobiledata,
      'linkedin' => Icons.work,
      'instagram' => Icons.camera_alt,
      'youtube' => Icons.play_circle,
      'email' || 'gmail' => Icons.email,
      _ => Icons.public,
    };
