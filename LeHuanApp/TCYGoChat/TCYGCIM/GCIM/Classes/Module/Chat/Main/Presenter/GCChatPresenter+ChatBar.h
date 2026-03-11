//
//  GCChatPresenter+ChatBar.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  处理ChatBar业务逻辑

#import "GCChatPresenter.h"
#import "TZImagePickerController.h"
#import "QX9_GCCommonExpressionViewController_MY7.h"
#import "QX9_GCChatCameraViewController_MY7.h"

@interface GCChatPresenter (ChatBar) <GCChatBarDelegate, GCCommonExpressionViewControllerDelegate, TZImagePickerControllerDelegate,GCChatCameraViewControllerDelegate>

/// 更新更多面板
- (void)updateMoreView;

- (void)showVideoCardTips;

@end



