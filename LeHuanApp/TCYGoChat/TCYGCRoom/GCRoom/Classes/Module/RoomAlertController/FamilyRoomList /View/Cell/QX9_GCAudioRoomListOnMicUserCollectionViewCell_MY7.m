//
//  GCAudioRoomListOnMicUserCollectionViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/4/25.
//

#import "QX9_GCAudioRoomListOnMicUserCollectionViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCAudioRoomListOnMicUserCollectionViewCell_MY7()
/* 用户头像 */
@property(nonatomic,strong)UIImageView *userImg;
@end
@implementation QX9_GCAudioRoomListOnMicUserCollectionViewCell_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data
-(void)setUserUrl:(NSString *)userUrl{
    _userUrl = userUrl;
    
    [self.userImg sd_setImageWithURL:[NSURL URLWithString:[userUrl gc_imageUrlWithQuality:20]]];
}

#pragma mark - UI

-(void)configSubview{
    
    // 头像
    [self.contentView addSubview:self.userImg];
    [self.userImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
}

#pragma mark - lazy

-(UIImageView *)userImg{
    if (!_userImg) {
        _userImg = [UIImageView new];
        _userImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_userImg, 8);
    }
    return _userImg;
}
@end
