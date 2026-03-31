import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../states/user_state.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/user_card.dart';

class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF9C8BFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'User Directory',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.people_alt_outlined,
                color: Colors.white.withValues(alpha: 0.9)),
          ),
        ],
      ),
      body: Column(
        children: [
          const SearchBarWidget(),
          Expanded(
            child: Consumer<UserProvider>(
              builder: (context, provider, _) {
                final state = provider.state;

                if (state is UserLoading) {
                  return const LoadingView();
                }

                if (state is UserError) {
                  return ErrorView(
                    message: state.message,
                    onRetry: provider.fetchUsers,
                  );
                }

                if (state is UserEmpty) {
                  return EmptyView(
                    message: provider.searchQuery.isNotEmpty
                        ? 'No users match "${provider.searchQuery}"'
                        : 'No users found',
                  );
                }

                if (state is UserLoaded) {
                  return Column(
                    children: [
                      if (state.isFromCache)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          color: const Color(0xFFFFF3E0),
                          child: Row(
                            children: [
                              const Icon(Icons.wifi_off,
                                  color: Color(0xFFE65100), size: 18),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Showing cached data — network unavailable',
                                  style: TextStyle(
                                    color: Color(0xFFE65100),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: provider.fetchUsers,
                                child: const Text(
                                  'Retry',
                                  style: TextStyle(
                                    color: Color(0xFF6C63FF),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 24),
                          itemCount: state.displayedUsers.length +
                              (state.hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == state.displayedUsers.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 40, vertical: 16),
                                child: provider.isLoadingMore
                                    ? const Center(
                                        child: CircularProgressIndicator(
                                          color: Color(0xFF6C63FF),
                                        ),
                                      )
                                    : ElevatedButton(
                                        onPressed: provider.loadMore,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF6C63FF),
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 14),
                                        ),
                                        child: const Text(
                                          'Load More',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                              );
                            }
                            return UserCard(
                                user: state.displayedUsers[index]);
                          },
                        ),
                      ),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
