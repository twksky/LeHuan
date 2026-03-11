//
//  QX9_GCMineBannerCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineBannerCell_MY7.h"

#import "GCPublic.h"

@interface QX9_GCMineBannerCell_MY7 ()

@property (nonatomic, strong) QX9_GCBannerView_MY7 *bannerView;
@end

@implementation QX9_GCMineBannerCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor = [UIColor clearColor];
        [self setUpUI];
    }
    return self;
}


- (void)setUpUI
{
    [self.contentView addSubview:self.bannerView];
    
}


- (QX9_GCBannerView_MY7 *)bannerView {
    if (!_bannerView) {
        _bannerView = [[QX9_GCBannerView_MY7 alloc] initWithFrame:CGRectMake(10, 0, Screen_W-20, GCScaleFloat(96))];
        GCViewRadius(_bannerView, 10);
    }
    return _bannerView;
}


- (void)updateBannerView:(GCBannerListModel *)bannerData
{
    if(bannerData){
        self.bannerView.model = bannerData;
    }
    
}

@end
