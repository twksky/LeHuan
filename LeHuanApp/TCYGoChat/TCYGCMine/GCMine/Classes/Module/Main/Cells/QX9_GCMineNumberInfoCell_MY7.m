//
//  QX9_GCMineNumberInfoCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineNumberInfoCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCMyPageModel_MY7.h"


@interface QX9_GCMineNumberInfoCell_MY7 ()

@property (nonatomic, strong)UIImageView *visitImgView;

@property (nonatomic ,strong)UILabel *friendLabel;
@property (nonatomic, strong)UILabel *followLabel;
@property (nonatomic, strong)UILabel *fansLabel;

@end

@implementation QX9_GCMineNumberInfoCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor whiteColor];
        self.backgroundColor = [UIColor whiteColor];
        [self setUI];
        
    }
    return self;
}

- (void)setUI
{
    NSArray *titles = @[@"好友",@"关注",@"粉丝",@"谁看过我"];
    CGFloat topY = 10;
    CGFloat itemH = 35;
    CGFloat bottomY = 10;
    
    UIView *containerView = UIView.new;
    containerView.backgroundColor = UIColor.whiteColor;
    
    [self.contentView addSubview:containerView];
    
    CGFloat offsetX = 16;
    
    CGFloat containerH = topY + itemH + bottomY;
    CGFloat containerW = (Screen_W - offsetX*2);
    [containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(0);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(containerH));
    }];
    
    
    CGFloat itemsW = (containerW)/titles.count;
    
    for (NSInteger i = 0; i<titles.count; i++) {
        CGFloat itemX =  i*itemsW;
        UIView *itemsView = UIView.new;
        itemsView.backgroundColor = [UIColor whiteColor];
        itemsView.tag = 9999 + i;
        [containerView addSubview:itemsView];
        [itemsView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(containerView.mas_top);
            make.left.equalTo(containerView.mas_left).offset(itemX);
            make.width.equalTo(@(itemsW));
            make.height.equalTo(@(itemH));
        }];
        if(i == titles.count -1){
            [self configVisitView:itemsView];
        }else{
            [self configNumberView:itemsView];
            UILabel *numberLabel = (UILabel *)[itemsView viewWithTag:100];
            [self setLabel:i label:numberLabel];
        }
        
        UILabel *desLabel = (UILabel *)[itemsView viewWithTag:101];
        desLabel.text = titles[i];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(itemsAction:)];
        [itemsView addGestureRecognizer:tap];
    }

}

- (void)setLabel:(NSInteger)index label:(UILabel *)label
{
    if(index == 0){
        self.friendLabel = label;
    }else if (index == 1){
        self.followLabel = label;
    }else if(index == 2){
        self.fansLabel = label;
    }
    
}

- (void)configNumberView:(UIView *)container
{
    UILabel *numberLable = UILabel.new;
    numberLable.textColor = [UIColor colorWithHexString:@"#3B3B3B"];
    numberLable.font = GCFont_Medium(12);
    numberLable.textAlignment = NSTextAlignmentCenter;
    numberLable.tag = 100;
    
    [container addSubview:numberLable];
    
    UILabel *desLabel = UILabel.new;
    desLabel.textColor = [UIColor colorWithHexString:@"#ADADAB"];
    desLabel.font = GCFont_Medium(10);
    desLabel.textAlignment = NSTextAlignmentCenter;
    desLabel.tag = 101;
    [container addSubview:desLabel];
    
    
    [numberLable mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(container.mas_top).offset(10);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(14));
    }];
    
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(numberLable.mas_bottom).offset(5);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(12));
    }];
    
   

}

- (void)configVisitView:(UIView *)container
{
    
    CGFloat imgH = 20;
    
    UIImageView *visitHeadImg = UIImageView.new;
   // visitHeadImg.backgroundColor = [UIColor redColor];
    visitHeadImg.contentMode = UIViewContentModeScaleAspectFill;
    visitHeadImg.userInteractionEnabled = YES;
    GCViewRadius(visitHeadImg, imgH/2.0f);
    [container addSubview:visitHeadImg];
    [visitHeadImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(container.mas_top).offset(6);
        make.centerX.equalTo(container.mas_centerX);
        make.height.width.equalTo(@(imgH));
    }];
    self.visitImgView = visitHeadImg;
    
    UILabel *desLabel = UILabel.new;
    desLabel.textColor = [UIColor colorWithHexString:@"#ADADAB"];
    desLabel.font = GCFont_Medium(10);
    desLabel.textAlignment = NSTextAlignmentCenter;
    desLabel.tag = 101;
    [container addSubview:desLabel];
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(visitHeadImg.mas_bottom).offset(3);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(12));
    }];
}




#pragma mark - actions
- (void)itemsAction:(UITapGestureRecognizer *)tap
{
    NSInteger index = tap.view.tag - 9999;
    if(index < 3){
        [GCIMModuleService selectTabFriendIndex:index+1];
    }else{
        !self.operationHandler ?: self.operationHandler(GCMineOption_VisitMe);
        
    }
}

#pragma mark - 更新

- (void)updateCell:(QX9_GCMyPageModel_MY7 *)myPage
{
    self.friendLabel.text = @(myPage.friends).stringValue;
    self.followLabel.text = @(myPage.follow).stringValue;;
    self.fansLabel.text = @(myPage.fans).stringValue;
    NSString *quilityUrl = [myPage.beVisitIcon gc_imageUrlWithQuality:40];
    [self.visitImgView sd_setImageWithURL:[NSURL URLWithString:quilityUrl]];
}




@end
