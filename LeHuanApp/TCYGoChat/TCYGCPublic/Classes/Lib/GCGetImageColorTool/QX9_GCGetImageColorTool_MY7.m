//
//  GCGetImageColorTool.m
//  Pods
//
//  Created by HuanZheng on 2022/7/9.
//

#import "QX9_GCGetImageColorTool_MY7.h"
#import "UIImage+Palette.h"

@implementation QX9_GCGetImageColorTool_MY7

+ (void)getImageColorWithImage:(UIImage *)image completion:(void(^)(NSString *colorHex))completion {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [image getPaletteImageColorWithMode:ALL_MODE_PALETTE withCallBack:^(PaletteColorModel *recommendColor, NSDictionary *allModeColorDic, NSError *error) {
            NSString *colorStr = @"#6D6F76"; //如果没有取得图片颜色，默认使用该颜色
            if (recommendColor.imageColorString.length) {
                colorStr = recommendColor.imageColorString;
            } else {
                if ([allModeColorDic objectForKey:@"vibrant"]) {
                    // 普通亮度高饱和类
                    PaletteColorModel *colorModel = [allModeColorDic objectForKey:@"vibrant"];
                    colorStr = colorModel.imageColorString;
                }
            }
            !completion ?: completion(colorStr);
        }];
    });
}

@end
