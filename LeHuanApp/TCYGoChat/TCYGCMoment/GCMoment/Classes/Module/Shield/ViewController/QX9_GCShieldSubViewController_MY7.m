//
//  GCShieldSubViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/27.
//

#import "QX9_GCShieldSubViewController_MY7.h"

#import <GCPublic/GCPublic.h>
#import "QX9_GCShieldPhotoCell_MY7.h"
#import "QX9_GCShieldSignatureCell_MY7.h"
#import "QX9_GCShieldVideoCell_MY7.h"
#import "QX9_GCShieldMomentListModel_MY7.h"

#import <GCPublic/GCDataSource.h>

#import <GCPublic/QX9_GCBrowserViewController_MY7.h>

@interface QX9_GCShieldSubViewController_MY7 ()

@property (nonatomic, strong) NSMutableArray * dataArr;


@end

@implementation QX9_GCShieldSubViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self setupUI];
    [self setupDataIsNext:NO];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}
#pragma mark- Data

/// 获取数据
/// @param isNext 是否上拉
- (void)setupDataIsNext:(BOOL)isNext {
    if (!isNext) {
        self.tableView.nextPosition = 0;
    }
    WeakSelf(self);
    [[[self.api makeDataClass:[QX9_GCShieldMomentListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCShieldMomentListModel_MY7 * model = response.data;
            [self.tableView refreshSuccessWithHasNextPage:model.hasNext];
            self.tableView.nextPosition = model.nextPos;
            if (isNext) {
                [self.dataArr addObjectsFromArray:model.items];
            } else {
                self.dataArr = [NSMutableArray arrayWithArray:model.items];
            }
            
            [self.tableView reloadData];
        } else {
            [self.tableView refreshFailure];
        }
        
    }] getMomentBlockListWithPos:self.tableView.nextPosition size:20];
   

}

#pragma mark- initUI
//初始化UI
- (void)setupUI {
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    self.tableView.estimatedRowHeight = 45;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    [self setExtraCellLineHidden:_tableView];
    
    WeakSelf(self);
    
//    [self.tableView attachRefreshHeaderBlock:^{
//        StrongSelf(self);
//        [self setupDataIsNext:NO];
//    }];
    [self.tableView attachRefreshFooterBlock:^{
        [weakself setupDataIsNext:YES];
    }];
    
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).offset(CGPointMake(0, -80))
        .btnAction(^(MWPageState state) {
            
        });
    // 设置无网络界面
    self.tableView.makePageState(MWPageStateNetworkUnreachable)
        .btnAction(^(MWPageState state) {
            [weakself setupDataIsNext:NO];
        });
}

#pragma mark -TableView DataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    GCShieldMomentItem * item = self.dataArr[indexPath.row];

    if (item.moment.contentType == GCMomentContentTypePhoto || item.moment.contentType == GCMomentContentTypeTextPhoto) {
        static NSString *CellIdentifier = @"GCShieldPhotoCell";
        
        QX9_GCShieldPhotoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            
            cell = [[QX9_GCShieldPhotoCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
        }
        [cell setCellData:item];
        
        WeakSelf(cell);
        [cell setCancelBlockBlk:^(GCShieldMomentItem * _Nonnull data) {
            //取消屏蔽
            StrongSelf(cell);
            NSIndexPath * cellIndexPath = [tableView indexPathForCell:cell];
            [self cancelBlockWithId:data.moment.momentId indexPath:cellIndexPath];
        }];
        
        [cell setGoUserInfoBlk:^(int64_t userId) {
           //去用户详情
            [self goUserDetailWithUserId:userId];
        }];
        [cell setImgClickBlk:^(NSInteger index, NSArray <GCPhotoModel *> * _Nonnull imgArr) {
           //图片浏览
            [self photoBrowserWithImgArr:imgArr index:index];
        }];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
        
    } else if (item.moment.contentType == GCMomentContentTypeSignature) { //签名
        static NSString *CellIdentifierSignature = @"GCShieldSignatureCell";
        
        QX9_GCShieldSignatureCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSignature];
        if (cell == nil) {
            
            cell = [[QX9_GCShieldSignatureCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSignature];
        }
        
        [cell setCellData:item];
        
        WeakSelf(cell);
        [cell setCancelBlockBlk:^(GCShieldMomentItem * _Nonnull data) {
            //取消屏蔽
            StrongSelf(cell);
            NSIndexPath * cellIndexPath = [tableView indexPathForCell:cell];
            [self cancelBlockWithId:data.moment.momentId indexPath:cellIndexPath];
        }];
        
        [cell setGoUserInfoBlk:^(int64_t userId) {
           //去用户详情
            [self goUserDetailWithUserId:userId];
        }];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
        
    } else if (item.moment.contentType == GCMomentContentTypeVideo || item.moment.contentType == GCMomentContentTypeTextVideo) { //视频
        
        static NSString *CellIdentifierGCShieldVideoCell = @"GCShieldVideoCell";
        
        QX9_GCShieldVideoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierGCShieldVideoCell];
        if (cell == nil) {
            
            cell = [[QX9_GCShieldVideoCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierGCShieldVideoCell];
        }
        
        [cell setCellData:item];
        
        WeakSelf(cell);
        [cell setCancelBlockBlk:^(GCShieldMomentItem * _Nonnull data) {
            //取消屏蔽
            StrongSelf(cell);
            NSIndexPath * cellIndexPath = [tableView indexPathForCell:cell];
            [self cancelBlockWithId:data.moment.momentId indexPath:cellIndexPath];
        }];
        
        [cell setVideoPlayBlk:^(GCVideoModel * _Nonnull video) {
              //视频
            [self videoBrowserWithVideo:video];
        }];
        
        [cell setGoUserInfoBlk:^(int64_t userId) {
           //去用户详情
            [self goUserDetailWithUserId:userId];
        }];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
        
    } else { //其他
        static NSString *CellIdentifier = @"GCShieldPhotoCell";
        
        QX9_GCShieldPhotoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            
            cell = [[QX9_GCShieldPhotoCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
        }
        [cell setCellData:item];
        
        WeakSelf(cell);
        [cell setCancelBlockBlk:^(GCShieldMomentItem * _Nonnull data) {
            //取消屏蔽
            StrongSelf(cell);
            NSIndexPath * cellIndexPath = [tableView indexPathForCell:cell];
            [self cancelBlockWithId:data.moment.momentId indexPath:cellIndexPath];
        }];
        
        [cell setGoUserInfoBlk:^(int64_t userId) {
           //去用户详情
            [self goUserDetailWithUserId:userId];
        }];
        [cell setImgClickBlk:^(NSInteger index, NSArray * _Nonnull imgArr) {
           //图片浏览
        }];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
}

#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    //点击cell操作
}

- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
    
}

#pragma mark- Event

/// 用户详情
/// @param userId id
- (void)goUserDetailWithUserId:(int64_t)userId {
    UIViewController * vc = [GCMineModuleService getUserInfoViewController:userId withFromType:GCUserDetailFromTypeNone];
    [self.navigationController pushViewController:vc animated:YES];
}


/// 取消屏蔽
/// @param momentId id
- (void)cancelBlockWithId:(int64_t)momentId indexPath:(NSIndexPath *)indexPath {
    WeakSelf(self);
    
    [[[self.api makeHudOption:MWProgressHudOptionAll]makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            MWToast.showMsg(@"取消屏蔽成功");
            [self.dataArr removeObjectAtIndex:indexPath.row];
            [self.tableView beginUpdates];
            [self.tableView deleteRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:indexPath.row inSection:0]] withRowAnimation:UITableViewRowAnimationAutomatic];
            [self.tableView endUpdates];
        }
        
    }] beBlockWithIsUnBlock:YES targetType:GCBlockMoment targetId:momentId];
}

/// 图片浏览
- (void)photoBrowserWithImgArr:(NSArray *)imgArr index:(NSInteger)index {
    
    [QX9_GCBrowserViewController_MY7 browseCusModels:imgArr imgKey:GCKeyPath(GCPhotoModel.new, src) index:index type:AFBrowserTypeDefault];
}

/// 视频浏览
/// @param video 视频
- (void)videoBrowserWithVideo:(GCVideoModel *)video {
    QX9_GCBrowserItemModel_MY7 * item = [QX9_GCBrowserItemModel_MY7 new];
    item.type = GCBrowserTypeVideo;
    item.src = video.src;
    item.coverUrl = video.cover;
    item.width = video.width;
    item.height = video.height;
    item.duration = video.duration;
    
    [QX9_GCBrowserViewController_MY7 browseVideoModels:@[item] index:0];
}

#pragma mark- Setting Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

@end
