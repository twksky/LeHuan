//
//  GCMineModuleService+Extension.m
//  GCMine
//
//  Created by apple on 2022/1/12.
//

#import "GCMineModuleService+Extension.h"


#import "QX9_GCMainMineViewController_MY7.h"

#import "QX9_GCOtherPersonPageViewController_MY7.h"

#import "QX9_GCPersonPageViewController_MY7.h"

#import "GCPublic.h"


#import "QX9_GCVoiceSignatureViewController_MY7.h"
#import "QX9_GCUserInfoAblumViewController_MY7.h"

#import "QX9_GCOtherIntroduceViewController_MY7.h"

#import "QX9_GCIntroduceEditViewController_MY7.h"
#import "QX9_GCEditInfoViewController_MY7.h"
#import "QX9_GCNormalSettingViewController_MY7.h"
//#import "QX9_GCExchangeRecordViewController_MY7.h"
#import "QX9_GCNewMsgSettingViewController_MY7.h"

#import "GCUserInfoModel.h"

#import "GCAccostViewController.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation GCMineModuleService (Extension)

#pragma mark - 获取控制器
/// 获取我的控制器
+ (UIViewController *)getMineViewController {
    return QX9_GCMainMineViewController_MY7.new;
}

/// 获取用户详情控制器
+ (UIViewController *)getUserInfoViewController:(int64_t)userId
                                   withFromType:(GCUserDetailFromType)fromType {
    if (userId == MWCache.user.userId) {
        QX9_GCPersonPageViewController_MY7 * vc = QX9_GCPersonPageViewController_MY7.new;
        return vc;
        
    }
    QX9_GCOtherPersonPageViewController_MY7 * vc = [[QX9_GCOtherPersonPageViewController_MY7 alloc] initWithUserId:userId];
    return vc;
}

///// 获取真人认证控制器
//+ (UIViewController *)getRealAuthViewController {
//    return QX9_GCRealAuthDesViewController_MY7.new;
//}
//
///// 身份认证
//+ (UIViewController *)getIdAuthViewController {
//    return QX9_GCNameAuthViewController_MY7.new;
//}

/// 获取认证cell

/// 获取语音签名控制器
+ (UIViewController *)getVoiceSignatureViewController {
    return QX9_GCVoiceSignatureViewController_MY7.new;
}

///// 注销账号
//+ (UIViewController *)getDeleteAccountViewController {
//    return QX9_GCWriteOffViewController_MY7.new;
//}

/// 隐私设置

/// 获取谁看过我控制器
//+ (UIViewController *)getHistoryViewController {
//    return QX9_GCHistoryViewController_MY7.new;
//}

/// 获取 他人自我介绍 控制器
+ (UIViewController *)getOtherIntroduceViewController {
    return QX9_GCOtherIntroduceViewController_MY7.new;
}

//+ (UIViewController *)getChargeSetingViewController {
//    return QX9_GCChargeSetingViewController_MY7.new;
//}

+ (UIViewController *)getIntroduceEditViewController {
    return QX9_GCIntroduceEditViewController_MY7.new;
}

+ (UIViewController *)getEditInfoViewControlle {
    return QX9_GCEditInfoViewController_MY7.new;
}

+ (UIViewController *)getNormalSettingViewController {
    return QX9_GCNormalSettingViewController_MY7.new;
}

//+ (UIViewController *)getGCExchangeRecordViewController {
//    return QX9_GCExchangeRecordViewController_MY7.new;
//}

+ (UIViewController *)getGCUserInfoAblumViewController {
    return QX9_GCUserInfoAblumViewController_MY7.new;
}

//+ (UIViewController *)getGCCoinRecordViewController {
//
//}

//+ (UIViewController *)getGCIncomeViewController {
//
//}

+ (UIViewController *)getNewMsgSettingViewController {
    return QX9_GCNewMsgSettingViewController_MY7.new;
}

//+ (UIViewController *)getUploadVideoShowViewController {
//    return QX9_GCVideoShowUploadViewController_MY7.new;
//}


//+ (UIViewController *)getPhoneAuthViewController {
//
//}


#pragma mark - 跳转控制器
/// 跳转客服控制器
+ (void)pushCustomerServiceViewController {

}


#pragma mark - 签到弹窗
/// 签到弹窗
/// @param isAuto 是否自动，自动一天显示一次， 非自动手动调用
/// @param isShowHud 接口是否展示loading，首页不展示
///

/// 我的红点数
+ (void)getMineTabPoint {
    [QX9_GCMainMineViewController_MY7 getMineTabPoint];
}


/// 语音签名是否审核中
+ (void)voiceSignatureIsWaitForReview:(void(^)(BOOL isReview))checkBlk {
    [[[[GCApi new] makeDataClass:GCUserInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCUserInfoModel *model = [GCUserInfoModel yy_modelWithJSON:response.responseObject];
        
            if (model.voiceStatus == GCEditVoiceSignStatusTypeReview) {
                [Global_lh_Current_VC.view showmsg:(@"语音签名审核中，暂无法录制")];
                !checkBlk?:checkBlk(YES);
            } else {
                !checkBlk?:checkBlk(NO);
            }
            
        }
    }] getUserInfo:MWCache.user.userId];
}

+ (void)showSecondAlert
{

}

/// 实名认证 跳转
+ (void)idAuthPush {
    
}



+ (UIViewController *)getAccostViewController {
    return GCAccostViewController.new;
}

@end

#pragma clang diagnostic pop
