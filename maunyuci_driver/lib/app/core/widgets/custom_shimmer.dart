import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_colors.dart';
import '../utils/responsive_helper.dart';

class CustomShimmer {
  static Widget listTask({int itemCount = 3}) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: itemCount,
      separatorBuilder: (_, __) => SizedBox(height: R.h(12)),
      itemBuilder: (context, index) {
        return Container(
          padding: EdgeInsets.all(R.r(16)),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(R.r(16)),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Shimmer.fromColors(
            baseColor: AppColors.shimmerBase,
            highlightColor: AppColors.shimmerHighlight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _rect(width: R.w(88), height: R.h(18), radius: 6),
                    _rect(width: R.w(64), height: R.h(20), radius: 6),
                  ],
                ),
                SizedBox(height: R.h(14)),
                _rect(width: R.w(160), height: R.h(16), radius: 6),
                SizedBox(height: R.h(10)),
                _rect(width: double.infinity, height: R.h(12), radius: 6),
                SizedBox(height: R.h(12)),
                _rect(width: R.w(72), height: R.h(14), radius: 6),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget profile() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(R.w(16)),
      child: Shimmer.fromColors(
        baseColor: AppColors.shimmerBase,
        highlightColor: AppColors.shimmerHighlight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(R.w(16)),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(R.r(16)),
              ),
              child: Row(
                children: [
                  Container(
                    width: R.r(64),
                    height: R.r(64),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: R.w(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _rect(width: R.w(140), height: R.h(16), radius: 6),
                        SizedBox(height: R.h(8)),
                        _rect(width: R.w(110), height: R.h(12), radius: 6),
                        SizedBox(height: R.h(8)),
                        _rect(width: R.w(130), height: R.h(18), radius: 6),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: R.h(16)),
            _rect(width: double.infinity, height: R.h(84), radius: 16),
            SizedBox(height: R.h(16)),
            _rect(width: double.infinity, height: R.h(112), radius: 16),
          ],
        ),
      ),
    );
  }

  static Widget box({
    required double width,
    required double height,
    double borderRadius = 6,
    Color? baseColor,
    Color? highlightColor,
  }) {
    return Shimmer.fromColors(
      baseColor: baseColor ?? AppColors.shimmerBase,
      highlightColor: highlightColor ?? AppColors.shimmerHighlight,
      child: _rect(width: width, height: height, radius: borderRadius),
    );
  }

  static Widget _rect({
    required double width,
    required double height,
    double radius = 6,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(R.r(radius)),
      ),
    );
  }
}
