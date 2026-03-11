//
//  QX9_GCNewerHomeHeaderView_MY7.m
//  GCHome
//
//  Created by Apple on 2023/12/4.
//

#import "QX9_GCNewerHomeHeaderView_MY7.h"
#import "GCPublic.h"
#import "QX9_GCHomeEnterCollectionCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCWebViewURLHelp_MY7.h"
#import "TCYGCApi+Mine.h"

#define kHomeSuperSpaceX  10
#define kHomeItemSpaceX  8
#define kHomeColum     4

@interface QX9_GCNewerHomeHeaderView_MY7 ()<UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property(nonatomic,strong)UICollectionView *listCV;

@property(nonatomic,strong)NSArray *listArray;

@property (nonatomic,strong)NSMutableArray *visitArray;

@end

@implementation QX9_GCNewerHomeHeaderView_MY7

- (instancetype)init
{
    self = [super init];
    if(self){
        
       // self.backgroundColor = UIColor.whiteColor;
        [self setUI];
    }
    return self;
}


- (void)setUI
{
    [self listCV];
    
    if(MWCache.user.isFemale){
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self requestData];
        });
    }
}


- (NSArray *)listArray
{
    if(!_listArray){
        GCGlobalConfigIndexItem *firstItem = GCGlobalConfigIndexItem.new;
        
//        GCGlobalConfigIndexItem *secItem = GCGlobalConfigIndexItem.new;
//        secItem.itemId = GCHomeHeaderEnterTypeVoice;
        
        GCGlobalConfigIndexItem *thirdItem = GCGlobalConfigIndexItem.new;
    
        if(MWCache.user.isFemale){
            firstItem.itemId = GCHomeHeaderEnterTypeVisiteMe;
//            secItem.itemId = GCHomeHeaderEnterActiveData;
            thirdItem.itemId = GCHomeHeaderEnterTypeShare;
            GCGlobalConfigIndexItem *fourItem = GCGlobalConfigIndexItem.new;
            fourItem.itemId = GCHomeHeaderEnterTypeTask;
            if(GCHasShareOperation == 1){
                _listArray = @[firstItem,thirdItem,fourItem];
            }else{
                _listArray = @[firstItem,fourItem];
            }
            
        }else{
            firstItem.itemId = GCHomeHeaderEnterTypeVideo;
            thirdItem.itemId = GCHomeHeaderEnterTypeTask;
            _listArray = @[firstItem,thirdItem];
        }
    }
    return _listArray;
}


#pragma mark - getter

- (NSMutableArray *)visitArray
{
    if(!_visitArray){
        _visitArray = [NSMutableArray array];
    }
    return _visitArray;
}

/** listCV */
- (UICollectionView *)listCV{
    if(!_listCV) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 0;
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _listCV = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _listCV.contentInset = UIEdgeInsetsMake(10,kHomeSuperSpaceX, 10, kHomeSuperSpaceX);
        _listCV.showsHorizontalScrollIndicator = NO;
        _listCV.backgroundColor = UIColor.clearColor;
        _listCV.delegate = self;
        _listCV.dataSource = self;
        //_listCV.backgroundColor = [UIColor redColor];
//        _listCV.bounces = NO;// 禁止弹簧效果
        [self addSubview:_listCV];
        
        CGFloat collectionH = [QX9_GCNewerHomeHeaderView_MY7 collectionH];
        [_listCV registerClass:[QX9_GCHomeEnterCollectionCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_GCHomeEnterCollectionCell_MY7 class])];
        [_listCV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.mas_equalTo(self);
            make.height.mas_equalTo(collectionH);
        }];
    }
    return _listCV;
}


#pragma mark -- UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.listArray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    QX9_GCHomeEnterCollectionCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([QX9_GCHomeEnterCollectionCell_MY7 class]) forIndexPath:indexPath];
    GCGlobalConfigIndexItem *model = self.listArray[indexPath.row];
   
    [cell updateWithModel:model];
    
    if(model.itemId == GCHomeHeaderEnterTypeVisiteMe){
        [cell updateVisiteView:self.visitArray];
    }
    return cell;
    
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat itemsWidth = [QX9_GCNewerHomeHeaderView_MY7 itemsWidth];
    return CGSizeMake(itemsWidth,itemsWidth);
}


- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section
{
    return  kHomeItemSpaceX;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section{
    return  kHomeItemSpaceX;
}



- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    GCGlobalConfigIndexItem *model = self.listArray[indexPath.row];
    
    switch (model.itemId) {
        case GCHomeHeaderEnterTypeVideo:
            [GCRtcModuleService startVideoMatch];
            
            break;
        case GCHomeHeaderEnterTypeVoice:
            [GCRtcModuleService startAudioMatch];
            break;
        case GCHomeHeaderEnterTypeShare:
        {
            UIViewController * shareVc = [GCModuleService getWkWebViewControllerWihtUrl: [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
           // shareVc.hidesBottomBarWhenPushed = YES;
            [self.viewController.navigationController pushViewController:shareVc animated:YES];
        }
           
            break;
        case GCHomeHeaderEnterTypeVisiteMe:
        {
            UIViewController * vc = [GCMineModuleService getHistoryViewController];
            //vc.hidesBottomBarWhenPushed = YES;
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCHomeHeaderEnterTypeFreeChat:
        {
            // 不处理
        }
            break;
        case GCHomeHeaderEnterTypeTask:
        {
            UIViewController * vc = [GCMineModuleService getTaskViewController];
           // vc.hidesBottomBarWhenPushed = YES;
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
           
            break;
            
        case GCHomeHeaderEnterActiveData:{
            UIViewController *ctl = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeActiveData]];
            [self.viewController.navigationController pushViewController:ctl animated:YES];
        }
        default:
           
            break;
    }
    
    
}


- (void)requestData
{
    WeakSelf(self);
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        
        if(!response.isSuccess){
            return;
        }
        
        NSDictionary *dict = response.data;
        if(![dict isKindOfClass:[NSDictionary class]]){
            return;
        }
        
        NSArray *items = dict[@"items"];
        if(![items isKindOfClass:[NSArray class]]){
            return;
        }
        if(items.count <3) return;
        
        [weakself.visitArray removeAllObjects];
        
        for (NSInteger i = 0; i< 3; i++) {
            NSDictionary *user = items[i][@"user"];
            if(![user isKindOfClass:[NSDictionary class]]) continue;
            NSString *avatar = user[@"avatar"];
            if(avatar) [weakself.visitArray addObject:avatar];
        }
        [weakself.listCV reloadData];
        
       // GCLog(@"historyData:%@",response.data);
        
    }] getVisitHistoryWithIsMine:NO size:3 pos:0];
}




#pragma mark - size
+ (CGFloat)itemsWidth
{
   
    CGFloat contentWidth = Screen_W-kHomeSuperSpaceX*2-(kHomeColum-1)*kHomeItemSpaceX;
    
    CGFloat width = (contentWidth)/kHomeColum;
    
    return width;
}


+ (CGFloat)collectionH
{
    CGFloat topY = 10;
    CGFloat itemWidth = [QX9_GCNewerHomeHeaderView_MY7 itemsWidth];
    CGFloat bottomY = 10;
    CGFloat height = topY + itemWidth + bottomY;
    return height;
}


- (CGFloat)headerViewH:(BOOL)hiddenTv
{
    CGFloat collectionH = [QX9_GCNewerHomeHeaderView_MY7 collectionH];
    
    CGFloat tvWallViewH = hiddenTv ? 0 : 36 + 12;
    
    return collectionH + tvWallViewH;
    
}
@end
