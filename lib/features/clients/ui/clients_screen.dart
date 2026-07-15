import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/client_model.dart';
import 'package:focus/features/category/ui/widgets/category_list_widget.dart';
import 'package:focus/features/clients/bloc/clients_bloc.dart';
import 'package:focus/features/clients/bloc/clients_event.dart';
import 'package:focus/features/clients/bloc/clients_state.dart';
import 'package:focus/uikit/common/dashed_add_button.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

@RoutePage()
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffold,
      appBar: AppBar(
        backgroundColor: theme.background,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(12),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: theme.neutralWhite,
              unselectedLabelColor: theme.textPrimary,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.accent,
              ),
              tabs: [
                Tab(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _tabController.index == 0
                              ? Colors.transparent
                              : theme.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Клиенты',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                  ),
                ),
                Tab(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _tabController.index == 1
                              ? Colors.transparent
                              : theme.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Категории',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_ClientsList(), CategoryListWidget()],
      ),
    );
  }

  void _showAddClientDialog(BuildContext context) {
    _showEditClientDialog(context, null);
  }

  void _showEditClientDialog(BuildContext context, ClientModel? client) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final nameController = TextEditingController(text: client?.name);
    final phoneController = TextEditingController(text: client?.phone);
    final noteController = TextEditingController(text: client?.note);

    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            backgroundColor: theme.surface,
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    client == null
                        ? 'Добавить клиента'
                        : 'Редактировать клиента',
                    style: textTheme.title.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: nameController,
                    style: textTheme.text.copyWith(color: theme.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Имя',
                      hintText: 'Введите имя клиента',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: phoneController,
                    style: textTheme.text.copyWith(color: theme.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Телефон',
                      hintText: '+7...',
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: noteController,
                    style: textTheme.text.copyWith(color: theme.textPrimary),
                    decoration: const InputDecoration(labelText: 'Заметка'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'Отмена',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            softWrap: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: theme.accent,
                            foregroundColor: theme.neutralWhite,
                          ),
                          onPressed: () {
                            if (nameController.text.isNotEmpty) {
                              if (client == null) {
                                context.read<ClientsBloc>().add(
                                  ClientAdded(
                                    name: nameController.text,
                                    phone: phoneController.text,
                                    note: noteController.text,
                                  ),
                                );
                              } else {
                                context.read<ClientsBloc>().add(
                                  ClientUpdated(
                                    id: client.id,
                                    name: nameController.text,
                                    phone: phoneController.text,
                                    note: noteController.text,
                                  ),
                                );
                              }
                              Navigator.pop(context);
                            }
                          },
                          child: const Text(
                            'Добавить',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            softWrap: false,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

class _ClientsList extends StatelessWidget {
  const _ClientsList();

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    return BlocListener<ClientsBloc, ClientsState>(
      listenWhen:
          (prev, curr) =>
              curr.status == ClientsStatus.failure &&
              curr.errorMessage != null &&
              curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.errorMessage ?? 'Ошибка')));
      },
      child: BlocBuilder<ClientsBloc, ClientsState>(
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: DashedAddButton(
                  label: 'Добавить клиента',
                  onTap:
                      () => context
                          .findAncestorStateOfType<_ClientsScreenState>()
                          ?._showAddClientDialog(context),
                ),
              ),
              Expanded(child: _buildList(context, state, theme, textTheme)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    ClientsState state,
    AppColorTheme theme,
    AppTextTheme textTheme,
  ) {
    if (state.status == ClientsStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == ClientsStatus.failure) {
      return Center(child: Text('Ошибка: ${state.errorMessage}'));
    }
    if (state.clients.isEmpty) {
      return const Center(child: Text('Нет клиентов'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: state.clients.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final client = state.clients[index];
        return Container(
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.accent, width: 1),
            boxShadow: [
              BoxShadow(
                color: theme.accent.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _showEditClientDialog(context, client),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              client.name,
                              style: textTheme.subtitle.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: theme.textPrimary,
                              ),
                            ),
                            if (client.phone != null &&
                                client.phone!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                client.phone!,
                                style: textTheme.text.copyWith(
                                  color: theme.textPrimary.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, color: theme.error),
                        onPressed: () async {
                          final result = await showDialog<bool>(
                            context: context,
                            builder: (ctx) {
                              final theme2 = AppColorTheme.of(ctx);
                              final txt2 = AppTextTheme.of(ctx);
                              return Dialog(
                                backgroundColor: theme2.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Удалить клиента?',
                                        style: txt2.title.copyWith(
                                          color: theme2.textPrimary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Вы действительно хотите удалить клиента "${client.name}"?',
                                        style: txt2.text.copyWith(
                                          color: theme2.textPrimary.withOpacity(
                                            0.8,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextButton(
                                              onPressed:
                                                  () =>
                                                      Navigator.pop(ctx, false),
                                              child: const Text(
                                                'Отмена',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                softWrap: false,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextButton(
                                              style: TextButton.styleFrom(
                                                backgroundColor: theme2.accent,
                                                foregroundColor:
                                                    theme2.neutralWhite,
                                              ),
                                              onPressed:
                                                  () =>
                                                      Navigator.pop(ctx, true),
                                              child: const Text(
                                                'Удалить',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                softWrap: false,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                          if (result == true) {
                            context.read<ClientsBloc>().add(
                              ClientDeleted(id: client.id),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditClientDialog(BuildContext context, ClientModel client) {
    final state = context.findAncestorStateOfType<_ClientsScreenState>();
    state?._showEditClientDialog(context, client);
  }
}
