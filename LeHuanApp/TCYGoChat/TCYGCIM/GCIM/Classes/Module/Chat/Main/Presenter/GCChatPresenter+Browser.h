//
//  GCChatPresenter+Browser.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  处理浏览器业务逻辑

#import "GCChatPresenter.h"

@interface GCChatPresenter (Browser) <AFBrowserDelegate>

/// 浏览图片fen视频，不支持多个浏览
- (void)browsefen:(GCMessage *)msg cell:(GCMessageTableViewCell *)cell;
/// 浏览图片视频
- (void)browse:(GCMessage *)msg cell:(GCMessageTableViewCell *)cell;

///浏览用户卡片图片
- (void)browseCardImages:(NSArray<NSString *> *)images selectIndex:(NSUInteger)selectIndex;

@end



