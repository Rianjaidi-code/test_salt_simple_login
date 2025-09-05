import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_salt/core/constants/colors.dart';
import 'package:test_salt/core/presentation/auth/bloc/user/user_bloc.dart';

import '../widgets/shimmer_item.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(UserEvent.getUser());

    // pagination listener
    _scrollController.addListener(() {
      final state = context.read<UserBloc>().state;
      state.maybeWhen(
        success: (data, currentPage, isLastPage) {
          // ✅ hanya fetch kalau belum halaman terakhir
          if (!isLastPage &&
              _scrollController.position.pixels >=
                  _scrollController.position.maxScrollExtent - 100) {
            final nextPage = currentPage + 1;

            // ✅ extra guard: jangan request kalau nextPage lebih besar dari total page
            if (!isLastPage) {
              context.read<UserBloc>().add(UserEvent.getUser(page: nextPage));
            }
          }
        },
        orElse: () {},
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<UserBloc, UserState>(
        builder: (context, state) {
          return state.maybeWhen(
            loading: () => const Center(child: CircularProgressIndicator()),
            success: (items, currentPage, isLastPage) {
              return CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // SliverAppBar bisa ganti AppBar biasa
                  SliverAppBar(
                    pinned: true,
                    backgroundColor: AppColors.secondary,
                    title: Text(
                      'Home Page',
                      style: TextStyle(color: AppColors.white),
                    ),
                    leading: IconButton(
                      icon: Icon(Icons.arrow_back, color: AppColors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        child: Text(
                          'User List',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Kalau data kosong
                  if (items.isEmpty)
                    const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No data'),
                        ),
                      ),
                    )
                  else
                    // Grid user
                    SliverPadding(
                      padding: const EdgeInsets.all(8.0),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          return InkWell(
                            onTap: () {},
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 70,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(8.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.5),
                                    spreadRadius: 2,
                                    blurRadius: 5,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 200,
                                      height: 200,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(30),
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            items[index].avatar!,
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      items[index].firstName! +
                                          ' ' +
                                          items[index].lastName!,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      items[index].email!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }, childCount: items.length),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 1,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 1.3,
                            ),
                      ),
                    ),

                  // Loader untuk pagination
                  if (!isLastPage)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: ShimmerGridItem()),
                      ),
                    ),

                  if (isLastPage)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: Text('No more data')),
                      ),
                    ),
                ],
              );
            },
            orElse: () => const Scaffold(
              body: Center(child: Text("Something went wrong")),
            ),
          );
        },
      ),
    );
  }
}
