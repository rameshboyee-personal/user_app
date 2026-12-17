import 'dart:convert';

import 'package:flutter_grocery/common/models/api_response_model.dart';
import 'package:flutter_grocery/common/models/cart_model.dart';
import 'package:flutter_grocery/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_grocery/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_grocery/utill/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartRepo{
  final SharedPreferences? sharedPreferences;
  final DioClient? dioClient;
  CartRepo({required this.sharedPreferences, this.dioClient});

  bool get isLoggedIn => (sharedPreferences?.getString(AppConstants.token) ?? '').isNotEmpty;

  List<CartModel> getCartList() {
    List<String>? carts = [];
    List<CartModel> cartList = [];
    try{
      if(sharedPreferences!.containsKey(AppConstants.cartList)) {
        carts = sharedPreferences!.getStringList(AppConstants.cartList);
      }
      for (var cart in carts!) {
        cartList.add(CartModel.fromJson(jsonDecode(cart)));
      }
    }catch(e){
      sharedPreferences?.clear();
    }
    return cartList;
  }

  void addToCartList(List<CartModel> cartProductList) {

    List<String> carts = [];
    for (var cartModel in cartProductList) {
      carts.add(jsonEncode(cartModel));
    }
    sharedPreferences!.setStringList(AppConstants.cartList, carts);
  }

  Future<ApiResponseModel> getRemoteCartList() async {
    try {
      final response = await dioClient!.get(AppConstants.getCartUri);
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> syncRemoteCartList(List<CartModel> cartProductList) async {
    try {
      final response = await dioClient!.post(
        AppConstants.syncCartUri,
        data: {
          'cart': cartProductList.map((cartModel) => cartModel.toJson()).toList(),
        },
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

}