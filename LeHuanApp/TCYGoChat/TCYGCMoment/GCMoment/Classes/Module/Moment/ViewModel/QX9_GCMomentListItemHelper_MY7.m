//
//  GCMomentListItemHelper.m
//  GCMoment
//
//  Created by HuanZheng on 2022/1/20.
//

#import "QX9_GCMomentListItemHelper_MY7.h"
#import "TCYGCMomentBaseCellItem.h"
#import "QX9_GCMomentPhotosCellItem_MY7.h"
#import "QX9_GCMomentSignatureCellItem_MY7.h"
#import "QX9_GCMomentVideoCellItem_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <MWToast/MWToast.h>
#import "NSString+Extension.h"
#import "NSDate+Extension.h"
#import <GCPublic/GCApi+Moment.h>
#import "QX9_GCMomentBrowser_MY7.h"
#import "TCYGCPhotoListViewModel.h"
#import <MWAlerter/MWAlerter.h>
#import <GCPublic/QX9_GCFileTool_MY7.h>
#import <GCPublic/GCMineModuleService.h>
#import "QX9_GCMomentDetailViewController_MY7.h"
#import "TCYGCMomentSyncCenter.h"
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/GCApi+Home.h>
#import <GCPublic/GCIMModuleService.h>
#import <MWDataSync/MWDataSync.h>
#import <GCPublic/MWDataSync+Extension.h>
#import <GCPublic/GCReportModuleService.h>
#import "AFDownloader.h"
#import "TCYGCMessageContent.h"
#import "QX9_GCPlistInfo_MY7.h"
#import <GCPublic/QX9_GCDataUtils_MY7.h>

@interface QX9_GCMomentListItemHelper_MY7 ()
//图片+视频浏览器
@property (nonatomic, strong) QX9_GCMomentBrowser_MY7 *browser;

@end

@implementation QX9_GCMomentListItemHelper_MY7

//通过接口返回的列表数据生产对应的cellItem列表
- (NSArray *)itemsTransformFromModels:(NSArray<QX9_GCMomentModel_MY7 *> *)models {
    NSMutableArray *items = [NSMutableArray array];
    [models enumerateObjectsUsingBlock:^(QX9_GCMomentModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.owner) {
            MWDS_Sync(obj.owner, nickname.avatar.gender.account.ristStatus.status.muteStatus.birthDay.isPerfectInfo.wealth.charm.noble.phoneAuth.isAttention.isFans.liked.idAuth.realAuth);
        }
        GCMomentBaseCellItem *item = [self itemFromModel:obj];
        if (item) {
            [items addObject:item];
        }
    }];
    return items;
}

//通过接口model 生产 cellItem
- (GCMomentBaseCellItem *)itemFromModel:(QX9_GCMomentModel_MY7 *)model {
    GCMomentBaseCellItem *item = nil;
    switch (model.contentType) {
        case GCMomentContentTypePhoto:
        case GCMomentContentTypeTextPhoto: {
            item = [[QX9_GCMomentPhotosCellItem_MY7 alloc] initWithMomentId:model.momentId userId:model.userId];
            item.type = GCMomentListCellTypePhoto;
            [self setPhotoItem:(QX9_GCMomentPhotosCellItem_MY7 *)item model:model];
        }
            break;
            
        case GCMomentContentTypeSignature: {
            item = [[QX9_GCMomentSignatureCellItem_MY7 alloc] initWithMomentId:model.momentId userId:model.userId];
            item.type = GCMomentListCellTypeSignature;
            [self setSignatureItem:(QX9_GCMomentSignatureCellItem_MY7 *)item model:model];
        }
            break;
            
        case GCMomentContentTypeVideo:
        case GCMomentContentTypeTextVideo: {
            item = [[QX9_GCMomentVideoCellItem_MY7 alloc] initWithMomentId:model.momentId userId:model.userId];
            item.type = GCMomentListCellTypeVideo;
            [self setVideoItem:(QX9_GCMomentVideoCellItem_MY7 *)item model:model];
        }
            break;
            
        default:
            break;
    }

    [self setBaseItem:item model:model];
    return item;
}

/// 设置用户信息、交互按钮等通用数据
- (void)setBaseItem:(GCMomentBaseCellItem *)item model:(QX9_GCMomentModel_MY7 *)model {
    item.momentId = model.momentId;
    item.avatarUrl = [model.owner.avatar gc_imageUrlWithQuality:20];
    item.nickName = model.owner.disPlayName;
    item.showRedName = [model.owner getRedNameRights];
    item.age = [NSDate getAgeWithTimeStap:model.owner.birthDay];
    item.isMale = model.owner.gender == GCGenderTypeMale;
    item.showLikeView = MWCache.user.userId != model.owner.userId;
    item.isLiked = model.owner.liked;
    item.isShowLine = YES;
    item.passRealName = model.owner.idAuth;
    item.passRealPerson = model.owner.realAuth;
    item.isPraised = model.praised;
    item.textContent = model.text;
    if (item.type == GCMomentListCellTypeSignature) {
        item.textContent = @"";
    }
    item.publishTime = [NSDate stringFromTimeInterval:model.createTime dateFormat:GCDateFormatMomentList];
    item.nobleIconUrl = model.owner.noble.icon;
    item.praiseNum = model.praiseNum;
    item.commentNum = model.commentNum;
    item.forwardNum = 0;
    @weakify(self);
    item.avatarClickHandler = ^(id  _Nonnull item) {
        @strongify(self);
        switch (self.businessType) {
            case GCMomentItemHelperBusinessTypeSameCity:
            case GCMomentItemHelperBusinessTypeAll:
            case GCMomentItemHelperBusinessTypeAttention:
                break;
            case GCMomentItemHelperBusinessTypeDetail:
                break;
            default:
                break;
        }
       
        [self jump2UserInfoViewControllerWithUserId:model.userId];
    };
    item.praiseClickHandler = ^(GCMomentBaseCellItem *  _Nonnull cItem) {
        @strongify(self);
        if (!cItem.isPraised) {
            switch (self.businessType) {
                case GCMomentItemHelperBusinessTypeSameCity:
                case GCMomentItemHelperBusinessTypeAll:
                case GCMomentItemHelperBusinessTypeAttention:
                    break;
                case GCMomentItemHelperBusinessTypeDetail:
                    break;
                    
                default:
                    break;
            }
        }
        [self praiseWithMomentId:model.momentId item:cItem];
    };
    item.commentClickHandler = ^(id  _Nonnull cItem) {
        @strongify(self);
        if ([self.target respondsToSelector:@selector(commentClickEvent:item:)]) {
            [self.target commentClickEvent:model item:cItem];
        }
        switch (self.businessType) {
            case GCMomentItemHelperBusinessTypeSameCity:
            case GCMomentItemHelperBusinessTypeAll:
            case GCMomentItemHelperBusinessTypeAttention:
                break;
            case GCMomentItemHelperBusinessTypeDetail:
                return;
            
            default:
                break;
        }
        
        [self jump2MomentDetail:model fromComment:YES];
    };
    item.forwardClickHandler = ^(id  _Nonnull cItem) {
        @strongify(self);
        if ([self.target respondsToSelector:@selector(shareClickEvent:item:)]) {
            [self.target shareClickEvent:model item:cItem];
        }
        switch (self.businessType) {
            case GCMomentItemHelperBusinessTypeSameCity:
            case GCMomentItemHelperBusinessTypeAll:
            case GCMomentItemHelperBusinessTypeAttention:
                break;
            case GCMomentItemHelperBusinessTypeDetail:
                break;
            default:
                break;
        }
        [self shareActionWithModel:model];
    };
    item.didSelectHandler = ^(GCMomentBaseCellItem*  _Nonnull cItem) {
        @strongify(self);
        switch (self.businessType) {
            case GCMomentItemHelperBusinessTypeSameCity:
            case GCMomentItemHelperBusinessTypeAll:
            case GCMomentItemHelperBusinessTypeAttention: {
                int pageNum = [cItem pageNum];
            }
                break;
            case GCMomentItemHelperBusinessTypeDetail:
                return;
                
            default:
                break;
        }
        [self jump2MomentDetail:model fromComment:NO];
    };
    item.likeClickHandler = ^(id  _Nonnull item) {
        @strongify(self);
        switch (self.businessType) {
            case GCMomentItemHelperBusinessTypeSameCity:
            case GCMomentItemHelperBusinessTypeAll:
            case GCMomentItemHelperBusinessTypeAttention: {
                NSString *btnName = model.owner.liked ? @"私信" : @"搭讪";
                GCEvent event = model.owner.liked ? UEvent_Dynamic_Private: UEvent_Dynamic_Accost;
                [QX9_GCDataUtils_MY7 reportEvent:event targetId:model.userId];
                
            }
                break;
            case GCMomentItemHelperBusinessTypeDetail: {
                NSString *btnName = model.owner.liked ? @"私信" : @"搭讪";
                
                GCEvent event = model.owner.liked ? UEvent_Dynamic_Private: UEvent_Dynamic_Accost;
                [QX9_GCDataUtils_MY7 reportEvent:event targetId:model.userId];
            }
                break;
                
            default:
                break;
        }
        [self likeActionWithModel:model isFromBrowser:NO];
    };
}

/// 设置签名类型数据
- (void)setSignatureItem:(QX9_GCMomentSignatureCellItem_MY7 *)item model:(QX9_GCMomentModel_MY7 *)model {
    NSString *timeStr = [NSDate stringYMDFromTimeInterval:model.createTime];
    item.signatureTime = [NSString stringWithFormat:@"%@ #个性签名", timeStr];
    item.signatureContent = model.signature.text;
}

/// 设置图片类型数据
- (void)setPhotoItem:(QX9_GCMomentPhotosCellItem_MY7 *)item model:(QX9_GCMomentModel_MY7 *)model {
    NSMutableArray *photoList = [NSMutableArray array];
    int q = model.pictures.count > 1 ? 40 : 60;
    [model.pictures enumerateObjectsUsingBlock:^(GCPhotoModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCMomentPhotoModel_MY7 *photoModel = [QX9_GCMomentPhotoModel_MY7 new];
        photoModel.url = obj.src;
        photoModel.thumbUrl = [obj.src gc_imageUrlWithQuality:q];
        if ([obj validPhotoSize]) {
            photoModel.width = obj.width;
            photoModel.height = obj.height;
        } else {
            photoModel.width = 1;
            photoModel.height = 1;
        }
        [photoList addObject:photoModel];
    }];
    item.photoList = photoList;
    @weakify(self);
    item.photoClickHandler = ^(QX9_GCMomentPhotosCellItem_MY7 * _Nonnull cItem, NSUInteger pIndex) {
        @strongify(self);
        [self.browser browseWithMomentCellItem:cItem currentIndex:pIndex];
        switch (self.businessType) {
            case GCMomentItemHelperBusinessTypeSameCity:
            case GCMomentItemHelperBusinessTypeAll:
            case GCMomentItemHelperBusinessTypeAttention: {
            }
                break;
            case GCMomentItemHelperBusinessTypeDetail: {
            }
                break;
                
            default:
                break;
        }
        @weakify(self);
        self.browser.moreActionHandler = ^(NSUInteger currentIndex){
            @strongify(self);
            @weakify(self);
            NSString *msg = [NSString stringWithFormat:@"发送给%@好友",kAppName];
            [MWAlerter alertSheetTitle:@"更多操作" items:@[msg, @"下载保存", @"举报"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                @strongify(self);
                if (index == 1) {
                    QX9_GCMomentPhotoModel_MY7 *pModel = [photoList objectAtIndex:currentIndex];
                    [QX9_GCFileTool_MY7 saveImageToAlbum:pModel.url completion:^(NSError *error) {
                        MWToast.showMsg(error ? @"保存图片失败" : @"保存图片成功");
                    }];
                } else if (index == 2) {
                   
                    // 动态举报
                    [GCReportModuleService showReportReasonListWithCurrentVC:[self.browser getBrowserCtl] targetType:GCReportTargetTypeMoment targetId:model.momentId beReportedUserId:model.userId message:nil reportResulltBlock:^(BOOL isSuccess) {
                        if (isSuccess) {
                            GCLog(@"动态举报成功");
                        }
                        else{
                            GCLog(@"动态举报失败");
                        }
                    }];
                } else if (index == 0) {
                    QX9_GCMomentPhotoModel_MY7 *pModel = [photoList objectAtIndex:currentIndex];
                    [self forwardMsgToFriendWithModel:model photoModel:pModel];
                }
            }];
        };
        self.browser.praiseActionHandler = ^{
            @strongify(self);
            if (!cItem.isPraised) {
            }
            [self praiseWithMomentId:model.momentId item:cItem];
        };
        self.browser.forwardActionHanlder = ^(NSUInteger index) {
            @strongify(self);
            [self shareActionWithModel:model];
        };
        self.browser.likeActionHandler = ^{
            @strongify(self);
            NSString *btnName = model.owner.liked ? @"私信" : @"搭讪";
            [self likeActionWithModel:model isFromBrowser:YES];
        };
    };
}

// 设置视频类型item
- (void)setVideoItem:(QX9_GCMomentVideoCellItem_MY7 *)item model:(QX9_GCMomentModel_MY7 *)model {
    QX9_GCMomentVideoModel_MY7 *videoModel = [QX9_GCMomentVideoModel_MY7 new];
    videoModel.coverUrl = model.video.cover;
    if ([model.video validVideoSize]) {
        videoModel.width = model.video.width;
        videoModel.height = model.video.height;
    } else {
        videoModel.width = 1;
        videoModel.height = 1;
    }
    videoModel.url = model.video.src;
    item.video = videoModel;
    @weakify(self);
    item.videoClickHandler = ^(QX9_GCMomentVideoCellItem_MY7 * _Nonnull cItem) {
        @strongify(self);
        switch (self.businessType) {
            case GCMomentItemHelperBusinessTypeSameCity:
            case GCMomentItemHelperBusinessTypeAll:
            case GCMomentItemHelperBusinessTypeAttention: {
            }
                break;
            case GCMomentItemHelperBusinessTypeDetail: {
            }
                break;
                
            default:
                break;
        }
        if ([GCRtcModuleService tipRtcIfHasCall:YES]) {
            return;
        }
        [self.browser browseWithMomentCellItem:cItem currentIndex:0];
        @weakify(self);
        self.browser.moreActionHandler = ^(NSUInteger currentIndex){
            @strongify(self);
            @weakify(self);
            [MWAlerter alertSheetTitle:@"更多操作" items:@[@"下载保存", @"举报"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                @strongify(self);
                if (index == 0) {
                    NSString *path = [MWDownloadGroup filePathForUrl:model.video.src];
                    [QX9_GCFileTool_MY7 saveVideoToAlbum:path completion:^(NSError *error) {
                        MWToast.showMsg(error ? @"保存视频失败" : @"保存视频成功");
                    }];
                } else {
                    // 动态举报
                    [GCReportModuleService showReportReasonListWithCurrentVC:[self.browser getBrowserCtl] targetType:GCReportTargetTypeMoment targetId:model.momentId beReportedUserId:model.userId message:nil didSelectTypeBlock:^{
                        //暂停播放视频
                        [self.browser pauseVideo];
                    } reportResulltBlock:^(BOOL isSuccess) {
  
                    }];
                }
            }];
        };
        self.browser.praiseActionHandler = ^{
            @strongify(self);
            if (!cItem.isPraised) {
            }
            [self praiseWithMomentId:model.momentId item:cItem];
        };
        self.browser.forwardActionHanlder = ^(NSUInteger index){
            @strongify(self);
            [self shareActionWithModel:model];
        };
        self.browser.likeActionHandler = ^{
            @strongify(self);
            NSString *btnName = model.owner.liked ? @"私信" : @"搭讪";
            [self likeActionWithModel:model isFromBrowser:YES];
        };
    };
}

//点赞
- (void)praiseWithMomentId:(int64_t)momentId item:(GCMomentBaseCellItem *)item {
    if (item.isPraised) {
        MWToast.showMsg(@"您已点赞过");
        return;
    }
    item.isPraised = YES;
    [self.browser updateSupplementView];
    @weakify(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        [[GCMomentSyncCenter shareInstance] notifyChangeWithEvent:GCMomentSyncEventPraise uid:momentId num:item.praiseNum+1 state:YES];
        [self.browser updateSupplementView];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.showMsg(response.msg);
        item.isPraised = NO;
        [self.browser updateSupplementView];
    }] praiseMomentWithMomentId:momentId];
}

/// 喜欢 / 跳转到聊天页面
- (void)likeActionWithModel:(QX9_GCMomentModel_MY7 *)model isFromBrowser:(BOOL)isFromBrowser{
    if (model.owner.liked) {
        UIViewController *ctl = [GCIMModuleService getChatViewControllerWithUser:model.owner];
        if (isFromBrowser) {
            [self.browser pushCtl:ctl animated:YES];
        } else {
            [self.target.navigationController pushViewController:ctl animated:YES];
        }
    } else {
        @weakify(self);
        [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            model.owner.liked = YES;
            MWDS_Sync(model.owner, liked);
            [self.browser updateSupplementView];
        }] makeFailureHandler:^(MWResponseModel *response) {
            switch (response.code) {
                case GCResponseCodeFailedLackCoinNoRecharged:
                case GCResponseCodeFailedLackCoin :
                case GCResponseCodeFailedLackCoinTotal:
                {
                    [MWAlerter alertBalanceNotEnoughWithFrontPage:@"搭讪" isFake:response.code == GCResponseCodeFailedLackCoinTotal];
                }
                    break;

                default:
                    break;
            }
            MWToast.showMsg(response.msg);
        }] setHomeListLikeUserWithUserId:model.userId];
    }
}

/// 跳转到用户详情
- (void)jump2UserInfoViewControllerWithUserId:(int64_t)userId {
    
    GCUserDetailFromType fromType =  GCUserDetailFromTypeNone;
    switch (self.businessType) {
        case GCMomentItemHelperBusinessTypeSameCity:
        case GCMomentItemHelperBusinessTypeAll:
        case GCMomentItemHelperBusinessTypeAttention:
            fromType = GCUserDetailFromTypeMomentHome;
            break;
        case GCMomentItemHelperBusinessTypeDetail: {
            fromType = GCUserDetailFromTypeMomentDetail;
        }
            break;
        default:
            break;
    }
    UIViewController *ctl = [GCMineModuleService getUserInfoViewController:userId withFromType:fromType];
    [self.target.navigationController pushViewController:ctl animated:YES];
}

/// 跳转到动态详情
- (void)jump2MomentDetail:(QX9_GCMomentModel_MY7 *)momentModel fromComment:(BOOL)fromComment {
    QX9_GCMomentDetailViewController_MY7 *momentDetailCtll = [[QX9_GCMomentDetailViewController_MY7 alloc] init];
    momentDetailCtll.moment = momentModel;
    momentDetailCtll.activeCommentBar = fromComment;
    [self.target.navigationController pushViewController:momentDetailCtll animated:YES];
}

/// 分享
- (void)shareActionWithModel:(QX9_GCMomentModel_MY7 *)model {
    QX9_GCShareItem_MY7 * shareItem = [QX9_GCShareItem_MY7 new];
    shareItem.title = [NSString stringWithFormat:@"%@发表了最新动态，欢迎围观。",model.owner.nickname];
    shareItem.des = [NSString stringWithFormat:@"来%@，分享精彩瞬间，记录美好心情；",kAppName];
    shareItem.contentId = model.momentId;
    shareItem.iconUrl = model.owner.avatar;
    shareItem.shareType = GCShareContentTypeMoment;
    shareItem.contentUrl = @"";

    [MWAlerter alertShareWithItem:shareItem];
}

/// 发IM消息给好友
- (void)forwardMsgToFriendWithModel:(QX9_GCMomentModel_MY7 *)model photoModel:(QX9_GCMomentPhotoModel_MY7 *)photoModel {
    //目前业务只转发图片
    if (model.contentType == GCMomentContentTypePhoto || model.contentType == GCMomentContentTypeTextPhoto) {
        GCMessageContent *msgContent = [GCMessageContent contentWithImage:photoModel.url size:CGSizeMake(photoModel.width, photoModel.height) fileLength:0 original:NO];
        [GCIMModuleService forwardMsgContent:msgContent fromCtl:[self.browser getBrowserCtl]];
    }
}

/// 获取tab名称（埋点使用）
- (NSString *)getTabName {
    switch (self.businessType) {
        case GCMomentItemHelperBusinessTypeSameCity:
            return @"同城";

        case GCMomentItemHelperBusinessTypeAll:
            return @"全部";
            
        case GCMomentItemHelperBusinessTypeAttention:
            return @"关注";
        default:
            return @"";
            break;
    }
}

/// 获取动态内容类型名称（埋点使用）
- (NSString *)contentTypeNameWithContentType:(GCMomentContentType)contentType {
    switch (contentType) {
        case GCMomentContentTypePhoto:
        case GCMomentContentTypeTextPhoto:
            return @"图片";
        
        case GCMomentContentTypeVideo:
        case GCMomentContentTypeTextVideo:
            return @"视频";
        
        case GCMomentContentTypeSignature:
            return @"个性签名";
            
        default:
            return @"";
            break;
    }
}

#pragma mark - Getter

- (QX9_GCMomentBrowser_MY7 *)browser {
    if (!_browser) {
        _browser = [QX9_GCMomentBrowser_MY7 new];
    }
    return _browser;
}

@end
