import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/widgets/custom_loader_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import 'package:flutter_grocery/common/widgets/main_app_bar_widget.dart';
import 'package:flutter_grocery/common/widgets/no_data_widget.dart';
import 'package:flutter_grocery/common/widgets/paginated_list_widget.dart';
import 'package:flutter_grocery/common/widgets/product_widget.dart';
import 'package:flutter_grocery/features/category/domain/models/category_model.dart';
import 'package:flutter_grocery/features/category/providers/category_provider.dart';
import 'package:flutter_grocery/features/category/widgets/category_item_widget.dart';
import 'package:flutter_grocery/helper/responsive_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:provider/provider.dart';

class AllCategoriesScreen extends StatefulWidget {
  const AllCategoriesScreen({super.key});

  @override
  State<AllCategoriesScreen> createState() => _AllCategoriesScreenState();
}

class _AllCategoriesScreenState extends State<AllCategoriesScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
    if (categoryProvider.categoryList != null && categoryProvider.categoryList!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    } else {
      categoryProvider.getCategoryList(context, true).then((list) {
        if (list != null && mounted) {
          _load();
        }
      });
    }
  }

  Future<void> _load() async {
    final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
    categoryProvider.onChangeCategoryIndex(0, notify: false);
    categoryProvider.onChangeSelectIndex(-1, notify: false);

    if (categoryProvider.categoryList?.isNotEmpty ?? false) {
      final String firstCategoryId = categoryProvider.categoryList![0].id.toString();
      categoryProvider.getSubCategoryList(context, firstCategoryId);
      categoryProvider.initCategoryProductList(firstCategoryId, 1);
    }
  }

  String _activeCategoryOrSubId(CategoryProvider categoryProvider) {
    if (categoryProvider.selectedCategoryIndex >= 0 &&
        categoryProvider.subCategoryList != null &&
        categoryProvider.selectedCategoryIndex < categoryProvider.subCategoryList!.length) {
      return categoryProvider.subCategoryList![categoryProvider.selectedCategoryIndex].id.toString();
    }
    return categoryProvider.categoryList![categoryProvider.categoryIndex].id.toString();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        appBar: ResponsiveHelper.isDesktop(context) ? const MainAppBarWidget() : null,
        body: Center(
          child: SizedBox(
            width: Dimensions.webScreenWidth,
            child: Consumer<CategoryProvider>(
              builder: (context, categoryProvider, child) {
                if (categoryProvider.categoryList == null) {
                  return Center(child: CustomLoaderWidget(color: Theme.of(context).primaryColor));
                }
                if (categoryProvider.categoryList!.isEmpty) {
                  return NoDataWidget(title: getTranslated('category_not_found', context));
                }

                final double railWidth = ResponsiveHelper.isDesktop(context) ? 120 : 96;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Category Rail
                    Container(
                      width: railWidth,
                      margin: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                      height: double.maxFinite,
                      decoration: BoxDecoration(
                        color: Theme.of(context).hintColor.withValues(alpha: 0.02),
                      ),
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: categoryProvider.categoryList!.length,
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
                        itemBuilder: (context, index) {
                          CategoryModel category = categoryProvider.categoryList![index];
                          return InkWell(
                            onTap: () {
                              categoryProvider.onChangeCategoryIndex(index);
                              categoryProvider.onChangeSelectIndex(-1, notify: false);
                              categoryProvider.getSubCategoryList(context, category.id.toString());
                              categoryProvider.initCategoryProductList(category.id.toString(), 1);
                            },
                            child: CategoryItemWidget(
                              title: category.name,
                              icon: category.image,
                              isSelected: categoryProvider.categoryIndex == index,
                            ),
                          );
                        },
                      ),
                    ),

                    // Right Pane: Optional Subcategory Chips + Categorized Products
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (categoryProvider.subCategoryList != null && categoryProvider.subCategoryList!.isNotEmpty)
                            SizedBox(
                              height: 46,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Dimensions.paddingSizeSmall,
                                  vertical: 6,
                                ),
                                itemCount: categoryProvider.subCategoryList!.length + 1,
                                separatorBuilder: (_, __) => const SizedBox(width: 8),
                                itemBuilder: (context, idx) {
                                  final bool isAll = idx == 0;
                                  final bool isSelected = isAll
                                      ? categoryProvider.selectedCategoryIndex == -1
                                      : categoryProvider.selectedCategoryIndex == idx - 1;
                                  final String label = isAll
                                      ? getTranslated('all', context)
                                      : (categoryProvider.subCategoryList![idx - 1].name ?? '');

                                  return InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () {
                                      if (isAll) {
                                        categoryProvider.onChangeSelectIndex(-1);
                                        categoryProvider.initCategoryProductList(
                                          categoryProvider.categoryList![categoryProvider.categoryIndex].id.toString(),
                                          1,
                                        );
                                      } else {
                                        categoryProvider.onChangeSelectIndex(idx - 1);
                                        categoryProvider.initCategoryProductList(
                                          categoryProvider.subCategoryList![idx - 1].id.toString(),
                                          1,
                                        );
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).cardColor,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: isSelected
                                              ? Theme.of(context).primaryColor
                                              : Theme.of(context).shadowColor,
                                        ),
                                      ),
                                      child: Text(
                                        label,
                                        style: poppinsMedium.copyWith(
                                          fontSize: Dimensions.fontSizeSmall,
                                          color: isSelected
                                              ? Colors.white
                                              : Theme.of(context).textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final products = categoryProvider.subCategoryProductList?.products;
                                if (products == null) {
                                  return Center(child: CustomLoaderWidget(color: Theme.of(context).primaryColor));
                                }
                                if (products.isEmpty) {
                                  return NoDataWidget(
                                    isFooter: false,
                                    title: getTranslated('not_product_found', context),
                                  );
                                }

                                final bool useGrid = constraints.maxWidth >= 360;
                                final int crossAxisCount = constraints.maxWidth >= 800
                                    ? 4
                                    : (constraints.maxWidth >= 560 ? 3 : 2);

                                return SingleChildScrollView(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                  child: PaginatedListWidget(
                                    scrollController: _scrollController,
                                    onPaginate: (pageIndex) {
                                      categoryProvider.initCategoryProductList(
                                        _activeCategoryOrSubId(categoryProvider),
                                        pageIndex ?? 1,
                                      );
                                    },
                                    totalSize: categoryProvider.subCategoryProductList?.totalSize,
                                    offset: categoryProvider.subCategoryProductList?.offset,
                                    itemView: useGrid
                                        ? GridView.builder(
                                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: crossAxisCount,
                                              crossAxisSpacing: 10,
                                              mainAxisSpacing: 10,
                                              childAspectRatio: ResponsiveHelper.isDesktop(context) ? (1 / 1.45) : (1 / 1.75),
                                            ),
                                            physics: const NeverScrollableScrollPhysics(),
                                            shrinkWrap: true,
                                            itemCount: products.length,
                                            itemBuilder: (context, index) => ProductWidget(
                                              product: products[index],
                                              isGrid: true,
                                              isCenter: true,
                                            ),
                                          )
                                        : ListView.separated(
                                            physics: const NeverScrollableScrollPhysics(),
                                            shrinkWrap: true,
                                            itemCount: products.length,
                                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                                            itemBuilder: (context, index) => ProductWidget(
                                              product: products[index],
                                              isGrid: false,
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}


