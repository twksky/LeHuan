//
//  GCPublic.h
//  Pods
//
//  Created by alfie on 2022/1/11.
//
//  头文件

#ifndef GCPublic_h
#define GCPublic_h

// 第三方
#import <Masonry/Masonry.h>

#if __has_include(<MJRefresh/MJRefresh.h>)
#import <MJRefresh/MJRefresh.h>
#endif

#import <SDWebImage/SDWebImage.h>
#import <SDWebImage/SDImageCache.h>
#import <KVOController/KVOController.h>
#import <YYModel/YYModel.h>
#import <YYText/YYLabel.h>
#import <YYText/NSAttributedString+YYText.h>

#if __has_include(<MWToast/MWToast.h>)
#import <MWToast/MWToast.h>
#endif

#import <MWPageState/MWPageState.h>
#import <MWLottie/MOAnimationView.h>
#import <MWAmrRecord/MWAmrRecord.h>
#import <MWPlayer/MWAudioPlayer.h>
#import <MWUIKit/MWDefines.h>

//#import <Bugly/Bugly.h>
//#import <MWLog/MWLog.h>

// 基类
#import "GCBaseTableViewController.h"
#import "GCNavigationController.h"

// 分类
#import <YYCategories/UIColor+YYAdd.h>
#import <YYCategories/UIImage+YYAdd.h>
#import <YYCategories/UIControl+YYAdd.h>
#import "UIButton+Extension.h"
#import "UINavigationController+Extension.h"

#import "MWAlerter+GCExtension.h"
#import "UIColor+Extension.h"
#import "NSString+Extension.h"
#import "NSDate+Extension.h"
#import "UIScrollView+GCRefresh.h"


// 定义文件
#import "GCDefines_Enum.h"
#import "GCDefines_Key.h"
#import "GCDefines_Macro.h"
#import "GCDefines_Main.h"
#import "GCDefines_Notification.h"
#import "GCDefines_UI.h"
#import "GCDefines_Track.h"

// 全局文件
#import "GoChat.h"

#import "UIView+Loading.h"

#endif /* GCPublic_h */
