//
//  GCGuardHelper.m
//  AFBrowser
//
//  Created by pst on 2022/3/24.
//

#import "QX9_GCGuardHelper_MY7.h"
#import <GCPublic/GCDataSource.h>

@implementation QX9_GCGuardHelper_MY7
/// 获取守护天使等级对应的图片
/// @param guardianModel 守护天使
/// @param isSmall 是否是使用小头像 （弹窗：小图；页面/单个弹窗的头像：大图）
+(UIImage *)getGuardianImageWithGuardianModel:(GCGuardianModel *)guardianModel isSmall:(BOOL)isSmall{
    UIImage *resultImage = [UIImage new];
    // 使用小头像
    if (isSmall) {
        // 有守护天使
        if (guardianModel) {
            if (guardianModel.level.level < 1) {
                resultImage = [GCModuleService imageNamed:@"guard_toast_0"];
            }
            else if (guardianModel.level.level >= 1 && guardianModel.level.level <= 4){
                resultImage = [GCModuleService imageNamed:@"guard_toast_small_1-4"];
            }
            else if (guardianModel.level.level >= 5 && guardianModel.level.level <= 8){
                resultImage = [GCModuleService imageNamed:@"guard_toast_small_5-8"];
            }
            else if (guardianModel.level.level >= 9 && guardianModel.level.level <= 10){
                resultImage = [GCModuleService imageNamed:@"guard_toast_small_9_10"];
            }
            else if (guardianModel.level.level == 11){
                resultImage = [GCModuleService imageNamed:@"guard_toast_small_11"];
            }
        }
        else{
            resultImage = [GCModuleService imageNamed:@"guard_no_guardian_small"];
        }
    }
    // 页面使用
    else{
        // 有守护天使
        if (guardianModel) {
            if (guardianModel.level.level < 1) {
                resultImage = [GCModuleService imageNamed:@"guard_toast_0"];
            }
            else if (guardianModel.level.level >= 1 && guardianModel.level.level <= 4){
                resultImage = [GCModuleService imageNamed:@"guard_toast_1_4"];
            }
            else if (guardianModel.level.level >= 5 && guardianModel.level.level <= 8){
                resultImage = [GCModuleService imageNamed:@"guard_toast_5_8"];
            }
            else if (guardianModel.level.level >= 9 && guardianModel.level.level <= 10){
                resultImage = [GCModuleService imageNamed:@"guard_toast_9_10"];
            }
            else if (guardianModel.level.level == 11){
                resultImage = [GCModuleService imageNamed:@"guard_toast_11"];
            }
        }
        else{
            resultImage = [GCModuleService imageNamed:@"guard_no_guardian"];
        }
    }
    
    return resultImage;
}
@end
