//
//  GCMessageForwardViewController.m
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCMessageForwardViewController_MY7.h"
#import <MWAlerter/MWAlerter.h>
#import "QX9_GCIMForwardAlertView_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCFriendItemViewController_MY7.h"
#import "QX9_GCFriendContactViewController_MY7.h"
#import "QX9_GCFriendListModel_MY7.h"
#import "QX9_GCConversationListViewController_MY7.h"
#import "TCYGCMessageContent.h"
#import "QX9_GCIMForwardMsgModel_MY7.h"

@interface QX9_GCMessageForwardViewController_MY7 ()<AFPageClientDelegate>
//分页容器
@property (nonatomic, strong) AFPageClient *pageClient;
//分页对应Model
@property (nonatomic, strong) NSMutableArray *items;
@end

@implementation QX9_GCMessageForwardViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.removeOtherSameControllers = YES;
    self.hidesNavigationBar = YES;
    [self setupItems];
    [self.pageClient reloadData];
}

/// 初始化pageClient的item
- (void)setupItems {
    @weakify(self);
    QX9_GCConversationListViewController_MY7 *latestCtl = [[QX9_GCConversationListViewController_MY7 alloc] init];
    if (self.forwardMsg.msgType == GCMessageType_Video || self.businessType == GCForwardBusinessTypeAudioRoomInvite) {
        latestCtl.onlySingle = YES;
    }
    if (self.businessType == GCForwardBusinessTypePlayRoomInvite ||
        self.businessType == GCForwardBusinessTypeDefault) {
        latestCtl.topFamily = YES;
    }
    latestCtl.didSelectedHandler = ^(id _Nonnull model, BOOL isGroupChat) {
        @strongify(self);
        if (isGroupChat) {
            [self showSendAlert:nil familyInfo:model];
        } else {
            [self showSendAlert:model familyInfo:nil];
        }
    };
    AFPageItem *latestItem = [self itemWithChildController:latestCtl content:@"最近"];
    [self.items addObject:latestItem];
    
    QX9_GCFriendContactViewController_MY7 *friendCtl = [[QX9_GCFriendContactViewController_MY7 alloc] initWithStyle:UITableViewStyleGrouped];
    friendCtl.superController = self;
    friendCtl.isSelectMode = YES;
    friendCtl.filterOfficialFriend = YES;
    friendCtl.didSelectedHandler = ^(QX9_GCFriendModel_MY7 *model) {
        @strongify(self);
        [self showSendAlert:model.user familyInfo:nil];
    };
    AFPageItem *friendItem = [self itemWithChildController:friendCtl content:@"好友"];
    [self.items addObject:friendItem];
    
    QX9_GCFriendItemViewController_MY7 *attentionCtl = [[QX9_GCFriendItemViewController_MY7 alloc] initWithStyle:UITableViewStylePlain];
    attentionCtl.itemType = GCFriendItemTypeAttention;
    attentionCtl.superController = self;
    attentionCtl.isSelectMode = YES;
    attentionCtl.didSelectedHandler = ^(QX9_GCFriendModel_MY7 *model) {
        @strongify(self);
        [self showSendAlert:model.user familyInfo:nil];
    };
    AFPageItem *attentionItem = [self itemWithChildController:attentionCtl content:@"关注"];
    [self.items addObject:attentionItem];
    
    QX9_GCFriendItemViewController_MY7 *fansCtl = [[QX9_GCFriendItemViewController_MY7 alloc] initWithStyle:UITableViewStylePlain];
    fansCtl.itemType = GCFriendItemTypeFans;
    fansCtl.superController = self;
    fansCtl.isSelectMode = YES;
    fansCtl.didSelectedHandler = ^(QX9_GCFriendModel_MY7 *model) {
        @strongify(self);
        [self showSendAlert:model.user familyInfo:nil];
    };
    AFPageItem *fansItem = [self itemWithChildController:fansCtl content:@"粉丝"];
    [self.items addObject:fansItem];
}

/// 创建AFPageItem
/// @param childController 对应的控制器
/// @param content 内容
- (AFPageItem *)itemWithChildController:(UIViewController *)childController content:(NSString *)content {
    AFPageItem *item = AFPageItem.new;
    item.backgroundColor = [UIColor clearColor];
    item.childViewController = childController;
    item.content = content;
    item.textColor = GCColor_Text4;
    item.font = GCFont_Regular(16);
    item.selectedFont = GCFont_Bold(18);
    item.selectedTextColor = GCColor_Text1;
    item.itemSize = CGSizeMake(50, 30);
    return item;
}

/// 转发确认弹窗
/// @discuss 如果是单聊则 familyInfo为空， 如果是群里则 modoel 为空
- (void)showSendAlert:(GCUserModel *)userModel familyInfo:(GCFamilyModel *)familyInfo {
    if (self.businessType == GCForwardBusinessTypeDefault) {
        QX9_GCIMForwardAlertViewModel_MY7 *alertModel = [QX9_GCIMForwardAlertViewModel_MY7 new];
        if (userModel) {
            alertModel.nickName = userModel.disPlayName;
            alertModel.avatarUrl = [userModel.avatar gc_imageUrlWithQuality:20];
        } else {
            alertModel.nickName = familyInfo.name;
            alertModel.avatarUrl = [familyInfo.avatar gc_imageUrlWithQuality:20];
        }
        alertModel.contentModel = [self forwardMsgModel];
        CGSize contentSize = [alertModel contentSize];
        QX9_GCIMForwardAlertView_MY7 *alertView = [[QX9_GCIMForwardAlertView_MY7 alloc] initWithFrame:CGRectMake(0, 0, contentSize.width, contentSize.height) viewModel:alertModel];
        MWAlerter *alert = [MWAlerter alertCustomView:alertView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
        @weakify(alert);
        __weak typeof(self) weakSelf = self;
        alertModel.clickActionHandler = ^(NSUInteger index) {
            @strongify(alert);
            [alert hide];
            if (index == 1) {
                // 已经注销toast
                if (userModel.revoked == GCAccountRevokedStatusRevoked) {
                    MWToast.showMsg(GCKey_AccountRevokedTip);
                    return;
                }
                //转发消息逻辑
                weakSelf.selectUserOrFamilyHandler(userModel,familyInfo);
            }
        };
    } else if (self.businessType == GCForwardBusinessTypeAudioRoomInvite || self.businessType == GCForwardBusinessTypePlayRoomInvite) {
        @weakify(self);
        [MWAlerter alertTitle:@"温馨提示" msg:@"确定分享当前房间吗？" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
            
        } rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
            @strongify(self);
            !self.selectUserOrFamilyHandler ?: self.selectUserOrFamilyHandler(userModel, familyInfo);
        } hideWhenTouchOutside:YES];
    }
    
}

/// 数据转化
- (QX9_GCIMForwardMsgModel_MY7 *)forwardMsgModel {
    QX9_GCIMForwardMsgModel_MY7 *model = [[QX9_GCIMForwardMsgModel_MY7 alloc] init];
    GCMessageType msgType = self.forwardMsg.msgType;
    if (msgType == GCMessageType_Text ||
        msgType == GCMessageType_At) {
        model.contentType = GCIMForwardContentTypeText;
        GCTextMessageContent *content = (GCTextMessageContent *)self.forwardMsg;
        model.text = content.text;
    } else if (msgType == GCMessageType_Image) {
        model.contentType = GCIMForwardContentTypePhoto;
        GCImageMessageContent *content = (GCImageMessageContent *)self.forwardMsg;
        GCPhotoModel *pModel = [GCPhotoModel new];
        pModel.src = [content.remoteUrl gc_imageUrlWithQuality:40];
        pModel.width = content.width;
        pModel.height = content.height;
        model.photo = pModel;
    } else if (msgType == GCMessageType_Video) {
        model.contentType = GCIMForwardContentTypeVideo;
        GCVideoMessageContent *content = (GCVideoMessageContent *)self.forwardMsg;
        GCVideoModel *vModel = [GCVideoModel new];
        vModel.src = content.remoteUrl;
        vModel.width = content.width;
        vModel.height = content.height;
        vModel.duration = (int32_t)content.duration;
        vModel.cover = [content.remoteCoverUrl gc_imageUrlWithQuality:40];
        model.video = vModel;
    }
    return model;
}

- (void)backAction {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - GCFriendDataInteractPotocol

- (void)friendDataInteractType:(GCFriendInteractType)type model:(id)model {
   
}

- (void)reloadAllData {
    [self.items enumerateObjectsUsingBlock:^(AFPageItem*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        id<GCFriendDataInteractPotocol> childController = (id<GCFriendDataInteractPotocol>)obj.childViewController;
        [childController reloadAllData];
    }];
}

#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return self.items.count;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    AFPageItem *item = [self.items objectAtIndex:index];
    return item;
}

/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
    //处理需要停止播放的音频
    [MWAudioPlayer stop];
}

/// 自定义头部菜单栏的leftView
- (UIView *)leftViewForSegmentInPageClient:(AFPageClient *)pageClient {
    UIView *leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 40, 30)];
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
    [leftView addSubview:backBtn];
    [backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(leftView);
    }];
    return leftView;
}

#pragma mark -Getter
// 分页控件
-(AFPageClient *)pageClient{
    if (!_pageClient) {
        // pageClient
        AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
        configuration.backgroundColor = UIColor.whiteColor;
        configuration.itemSpace = 15;
        CGFloat padding = (Screen_W - 200 - 40) / 2;
        configuration.insets = UIEdgeInsetsMake(0, padding, 0, padding);
        configuration.showScrollBar = NO;
        _pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, StatusBar_H, Screen_W, Screen_H-StatusBar_H)) parentController:self configuration:configuration];
        _pageClient.delegate = self;
        UITableView *tableView = [_pageClient performSelector:@selector(tableView)];
        tableView.scrollEnabled = NO;
        tableView.allowsSelection = NO;
        
        if (@available(iOS 13, *)) {
            tableView.automaticallyAdjustsScrollIndicatorInsets = NO;
        }
        if (@available(iOS 11.0, *)) {
            tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            UICollectionView *collectionView = [_pageClient performSelector:@selector(collectionView)];
            collectionView.allowsSelection = NO;
        });
    }
    return _pageClient;
}

- (NSMutableArray *)items {
    if (!_items) {
        _items = [NSMutableArray array];
    }
    return _items;
}

@end
