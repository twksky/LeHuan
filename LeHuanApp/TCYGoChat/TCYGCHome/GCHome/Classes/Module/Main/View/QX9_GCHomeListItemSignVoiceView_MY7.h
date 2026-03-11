//
//  GCHomeListItemSignVoiceView.h
//  AFBrowser
//
//  Created by pst on 2022/2/15.
//
//  首页语音签名view
#import <UIKit/UIKit.h>
#import <GCPublic/GCHomeListModel.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeListItemSignVoiceView_MY7 : UIView
/** model */
@property (nonatomic, strong) GCHomeListItemModel *model;

//点击语音签名
@property (nonatomic, copy) void(^clickVoiceSignActionHandler)(GCHomeListItemModel *model);


// 停止播放
-(void)stopPlay;

@end

NS_ASSUME_NONNULL_END
