//
//  GCRoomBannedView.h
//  GCRoom
//
//  Created by alfie on 2022/6/30.
//
//  房间被封禁视图

#import <UIKit/UIKit.h>

@interface QX9_GCRoomBannedView_MY7 : UIView

/** 返回按钮 */
@property (nonatomic, strong) UIButton           *backBtn;

/// 封禁原因
- (void)attachBannedReason:(NSString *)reason;

@end



