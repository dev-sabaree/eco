import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ecomerceapp/dependency_injection/injection.dart';
import 'package:go_router/go_router.dart';
import 'package:ecomerceapp/router/route_names.dart';
import'package:ecomerceapp/features/products/presentation/bloc/products/products_bloc.dart';
import'package:ecomerceapp/features/products/presentation/bloc/products/products_event.dart';
import'package:ecomerceapp/features/products/presentation/bloc/products/products_state.dart';
import 'package:ecomerceapp/l10n/app_localizations.dart';

class CategoryProductScreen extends StatelessWidget{
  
  final String category;

  const CategoryProductScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => sl<ProductsBloc>()..add(FetchProductsByCategoryRequested(category)),
      child: Scaffold(
        appBar: AppBar(title: Text('${l10n.productsIn} $category')),
        body: BlocBuilder<ProductsBloc, ProductsState>(
          builder: (context, state) {
            if (state is ProductsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ProductsLoaded) {
              return ListView.builder(
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ListTile(
                    leading: Image.network(
                    product.thumbnail,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                  title: Text(product.title),
                  subtitle: Text('\$${product.price}'),
                  trailing: Text(' ${product.rating}'),
                  onTap: () {
                  context.push(
                  RouteNames.productDetail,
                  extra: product.id,
                );
              },
            );
                },
              );
            } else if (state is ProductsError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}