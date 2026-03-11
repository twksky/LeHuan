//
//  GCChatPresenter+Browser.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "GCChatPresenter+Browser.h"
#import "QX9_GCImageMessageTableViewCell_MY7.h"
#import "QX9_GCVideoMessageTableViewCell_MY7.h"
#import <AFBrowser/AFDownloader.h>
#import "QX9_GCFileTool_MY7.h"
#import "GCMessagePreviewViewController.h"

@implementation GCChatPresenter (Browser)

/// 浏览图片fen视频，不支持多个浏览
- (void)browsefen:(GCMessage *)msg cell:(GCMessageTableViewCell *)cell {
    
    if ([msg.content isKindOfClass:GCImagefenMessageContent.class]) {
        if (((GCImagefenMessageContent *)msg.content).remoteUrl.length <= 0) {
            return;
        }
        long long timestamp = (long long)([[NSDate date] timeIntervalSince1970] * 1000);
        if( msg.expireTime>0 && (timestamp > msg.expireTime) ){
            return;
        }
        if (msg.isSender) {
            return;
        }
    }
    
    GCMessagePreviewViewController *chatVc = GCMessagePreviewViewController.new;
    chatVc.model = msg;
    [[GoChat currentVc].navigationController pushViewController:chatVc animated:YES];
}

/// 浏览图片视频，支持多个浏览
- (void)browse:(GCMessage *)msg cell:(GCMessageTableViewCell *)cell {
    if (msg.msgType == GCMessageType_Video) {
        // 音视频通话中，不播放
        if ([GCRtcModuleService tipRtcIfHasCall:YES]) return;
    }
    
    self.chatVm.browserIndexPath = [self.tableView indexPathForCell:cell];
    self.chatVm.browserItems = [self getBrowserItemsFromMessagesWithIndex:self.chatVm.browserIndexPath.row];
    if (!self.chatVm.browserItems.count) {
        if (msg.msgType == GCMessageType_Image) {
            MWToast.showMsg(@"图片已失效");
        } else if (msg.msgType == GCMessageType_Image_fen) {
            MWToast.showMsg(@"图片已失效");
        }else if (msg.msgType == GCMessageType_Video) {
            MWToast.showMsg(@"视频已失效");
        }
        return;
    }
    AFBrowserConfiguration *configuration = AFBrowserConfiguration.new.makeSelectedIndex(self.chatVm.browserSelectedIndex).makeDelegate(self);
    [AFBrowserViewController.new.makeConfiguration(configuration) browse];
}

///浏览用户卡片图片
- (void)browseCardImages:(NSArray<NSString *> *)images selectIndex:(NSUInteger)selectIndex {
    if (images.count == 0) {
        return;
    }
    self.chatVm.browserSelectedIndex = selectIndex;
    NSMutableArray *items = [NSMutableArray array];
    [images enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        AFBrowserItem *item = [AFBrowserItem itemWithImage:obj coverImage:[obj gc_imageUrlWithQuality:20] width:0 height:0 size:0];
        item.userInfo = @"isFromCard";
        [items addObject:item];
    }];
    self.chatVm.browserItems = items;
    AFBrowserConfiguration *configuration = AFBrowserConfiguration.new.makeSelectedIndex(self.chatVm.browserSelectedIndex).makeDelegate(self).makePageControlType(AFPageControlTypeText);
    [AFBrowserViewController.new.makeConfiguration(configuration) browse];
}


#pragma mark - AFBrowserDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInBrowser:(AFBrowserViewController *)browser  {
    return self.chatVm.browserItems.count;
}

/// 构造item数据源
- (AFBrowserItem *)browser:(AFBrowserViewController *)browser itemForBrowserAtIndex:(NSInteger)index {
    return self.chatVm.browserItems[index];
}

/// 返回转场的View
- (UIView *)browser:(AFBrowserViewController *)browser viewForTransitionAtIndex:(NSInteger)index{
    AFBrowserItem *item = [browser itemAtIndex:index];
    GCMessage *userInfo = item.userInfo;
    /// 当前数据有包含，找到对应的index和View，如果没有包含，说明当前的数据是从数据库中取出来的，没有显示在屏幕中，直接return nil就行了
    if (userInfo) {
        //用户卡片预览图片
        if ([userInfo isKindOfClass:NSString.class] && [userInfo isEqual:@"isFromCard"]) {
            return [self.cardView getImageTransitionViewWithIndex:index];
        }
        NSArray *visibleCells = self.tableView.visibleCells;
        NSIndexPath *indexPath;
        for (UITableViewCell *cell in visibleCells) {
            NSIndexPath *cellIndexPath = [self.tableView indexPathForCell:cell];
            GCMessage *msg = self.chatVm.data[cellIndexPath.row];
            if (msg.msgId == userInfo.msgId) {
                indexPath = cellIndexPath;
                break;
            }
        }
        if (indexPath) {
            GCMessageTableViewCell *cell = [self.tableView cellForRowAtIndexPath:indexPath];
            if ([cell isKindOfClass:QX9_GCImageMessageTableViewCell_MY7.class]) {
                QX9_GCImageMessageTableViewCell_MY7 *imageCell = (QX9_GCImageMessageTableViewCell_MY7 *)cell;
                return imageCell.imgView;
            } else if ([cell isKindOfClass:QX9_GCVideoMessageTableViewCell_MY7.class]) {
                QX9_GCVideoMessageTableViewCell_MY7 *videoCell = (QX9_GCVideoMessageTableViewCell_MY7 *)cell;
                return videoCell.imgView;
            }
        }
    }
    return nil;
}

- (void)browser:(AFBrowserViewController *)browser longPressActionAtIndex:(NSInteger)cellIndex {
    NSMutableArray *actions = [NSMutableArray arrayWithArray:@[MWAlertBrowserAction_SendToFriend, MWAlertBrowserAction_Save]];
    AFBrowserItem *item = [browser itemAtIndex:cellIndex];
    if ([item.userInfo isKindOfClass:NSString.class] && [item.userInfo isEqual:@"isFromCard"]) {
        //头部信息不做弹出菜单功能
        return;
    }
    GCMessage *msg = item.userInfo;
    if (!msg.isSender) [actions addObject:MWAlertBrowserAction_Report];
    [MWAlerter alertBrowserVc:browser itemIndex:cellIndex title:@"更多" actions:actions currentConversation:self.chatVm.conversation];
}

/// 从当前的消息数据中 取出图片的消息，并构造BrowserItem数据源
- (NSMutableArray <AFBrowserItem *> *)getBrowserItemsFromMessagesWithIndex:(NSInteger)index {
    
    NSMutableArray *itemArray = NSMutableArray.array;
    // 遍历当前会话的消息数组
    for (int i = 0; i < self.chatVm.data.count; i++) {
        GCMessage *msg = self.chatVm.data[i];
        if (msg.msgType == GCMessageType_Image) {
            // 图片类型
            GCImageMessageContent *content = msg.content;
            BOOL exists = [SDImageCache.sharedImageCache diskImageDataExistsWithKey:content.relativePath];
            id image = exists ? [SDImageCache.sharedImageCache imageFromCacheForKey:content.relativePath] : content.remoteUrl;
            if (image) {
                AFBrowserItem *item = [AFBrowserItem itemWithImage:image coverImage:image width:content.width height:content.height size:content.fileLength];
                item.userInfo = msg;
                if (index == i) self.chatVm.browserSelectedIndex = itemArray.count;
                [itemArray addObject:item];
            } else {
                if (index == i) {
                    GCLog(@"-------------------------- 浏览图片失败：%@ --------------------------", msg.yy_modelToJSONObject);
                    return nil;
                }
            }
        } else if (msg.msgType == GCMessageType_Video) {
            // 视频类型
            GCVideoMessageContent *content = msg.content;
            BOOL existsImage = [SDImageCache.sharedImageCache diskImageDataExistsWithKey:content.coverRelativePath];
            id coverImage = existsImage ? [SDImageCache.sharedImageCache imageFromCacheForKey:content.coverRelativePath] : content.remoteCoverUrl;
            BOOL existsVideo = [NSFileManager.defaultManager fileExistsAtPath:content.localUrl];
            id video = existsVideo ? content.localUrl : content.remoteUrl;
            if (coverImage) {
                AFBrowserVideoItem *item = [AFBrowserItem itemWithVideo:video coverImage:coverImage duration:content.duration width:content.width height:content.height];
                item.videoControlEnable = YES;
                item.userInfo = msg;
                if (index == i) self.chatVm.browserSelectedIndex = itemArray.count;
                [itemArray addObject:item];
            } else {
                if (index == i) {
                    GCLog(@"-------------------------- 浏览视频失败：%@ --------------------------", msg.yy_modelToJSONObject);
                    return nil;
                }
            }
        }
    }
    return itemArray;
}

/// 视频下载失败
- (void)browser:(AFBrowserViewController *)browser loadVideoFailed:(AFBrowserItem *)item error:(NSError *)error {
    
    if (error.code == MWDownloadBlockCode) {
        // 违规视频，更新状态
        GCMessage *msg = item.userInfo;
        msg.reviewStatus = GCMessageReviewStatusDisapproved;
        [GCDatabase updateMessage:msg property:MWProperty(msg, reviewStatus)];
    }
    
}


@end


