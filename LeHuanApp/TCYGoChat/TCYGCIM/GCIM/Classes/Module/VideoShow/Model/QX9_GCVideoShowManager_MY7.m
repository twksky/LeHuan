//
//  QX9_GCVideoShowManager_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/7/5.
//

#import "QX9_GCVideoShowManager_MY7.h"
#import "QX9_GCVideoShowViewCell_MY7.h"
#import "GoChat.h"

#import <GCPublic/GCPublic.h>

@interface QX9_GCVideoShowManager_MY7 ()<GKVideoScrollViewDataSource, GKVideoScrollViewDelegate>


@end

@implementation QX9_GCVideoShowManager_MY7



#pragma mark - getter
- (GKVideoScrollView *)portraitScrollView {
    if (!_portraitScrollView) {
        _portraitScrollView = [[GKVideoScrollView alloc] init];
        _portraitScrollView.dataSource = self;
        _portraitScrollView.delegate = self;
        [_portraitScrollView registerClass:QX9_GCVideoShowViewCell_MY7.class forCellReuseIdentifier:@"QX9_GCVideoShowViewCell_MY7"];
    }
    return _portraitScrollView;
}



- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

#pragma mark - GKVideoScrollViewDataSource

- (NSInteger)numberOfRowsInScrollView:(GKVideoScrollView *)scrollView
{
    return self.dataSource.count;
}


- (GKVideoViewCell *)scrollView:(GKVideoScrollView *)scrollView cellForRowAtIndexPath:(NSIndexPath *)indexPath {

    QX9_GCBaseVideoCell_MY7 *cell = [scrollView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCVideoShowViewCell_MY7.class) forIndexPath:indexPath];
    
    QX9_GCVideoListModel_MY7 *videoModel = self.dataSource[indexPath.row];
    [cell updateData:videoModel];
    
    cell.backHandler = ^{
        [GoChat.currentVc.navigationController popViewControllerAnimated:YES];
    };
    
    WeakSelf(self)
    cell.videoCallHandler = ^{
        [weakself startVideoCall:videoModel];
    };
    
    cell.topHandler = ^{
        [weakself pushToUserInfoView:videoModel];
    };
    
    return cell;
}

#pragma mark - Public

- (void)prepareCell:(QX9_GCBaseVideoCell_MY7 *)cell index:(NSInteger)index {
    // subclass implementation
    //[cell prepareVideo];
}

- (void)preloadVideoWithCell:(QX9_GCBaseVideoCell_MY7 *)cell index:(NSInteger)index {
    // subclass implementation
    [cell prepareVideo];
}

- (void)playVideoWithCell:(QX9_GCBaseVideoCell_MY7 *)cell index:(NSInteger)index {
    // subclass implementation
    [cell playVideo:^(NSError * _Nonnull error) {
        
    }];
}

- (void)stopVideoWithCell:(QX9_GCBaseVideoCell_MY7 *)cell index:(NSInteger)index {
    // subclass implementation
    [cell pauseVideo];
}


- (void)reloadData {
    [self.portraitScrollView reloadData];
}


#pragma mark - UIScrollViewDelegate

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self.currentCell scrollViewBeginDragging];
}

- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
    [self.currentCell scrollViewDidEndDragging];
}

#pragma mark -GKVideoScrollViewDelegate
// cell即将显示时调用，可用于请求播放信息
- (void)scrollView:(GKVideoScrollView *)scrollView willDisplayCell:(GKVideoViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    [self preloadVideoWithCell:(QX9_GCBaseVideoCell_MY7*)cell index:indexPath.row];
}

// cell结束显示时调用，可用于结束播放
- (void)scrollView:(GKVideoScrollView *)scrollView didEndDisplayingCell:(GKVideoViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    [self stopVideoWithCell:(QX9_GCBaseVideoCell_MY7*)cell index:indexPath.row];
}

// 结束滑动时显示的cell，可在这里开始播放
- (void)scrollView:(GKVideoScrollView *)scrollView didEndScrollingCell:(GKVideoViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    self.currentCell = (QX9_GCBaseVideoCell_MY7 *)cell;
    [self playVideoWithCell:(QX9_GCBaseVideoCell_MY7*)cell index:indexPath.row];
    
}




#pragma mark - actions

- (void)pushToUserInfoView:(QX9_GCVideoListModel_MY7 *)model
{
    UIViewController *ctl = [GCMineModuleService getUserInfoViewController:model.userId  withFromType:GCUserDetailFromTypeLinkVideoListShow];
    [GoChat.currentVc.navigationController pushViewController:ctl animated:YES];
}

- (void)stopCurrentCellPlay
{
    if(self.currentCell){
        [self.currentCell pauseVideo];
    }
}

- (void)startCurrentPlay
{
    if(self.currentCell){
        [self.currentCell playVideo:^(NSError * _Nonnull error) {
            
        }];
    }
}

- (void)startVideoCall:(QX9_GCVideoListModel_MY7 *)model
{
    [GCRtcModuleService startCallWithType:(GCCallTypeVideo) remoteUserId:model.userId entrance:(GCRtcEntranceVideoListShow) rtcInfo:nil completion:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [self stopCurrentCellPlay];
        }
    }];
}

@end
