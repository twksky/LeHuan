//
//  QX9_GCMineFirstOpCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineFirstOpCell_MY7.h"
#import "GCPublic.h"

@interface QX9_GCMineFirstOpCell_MY7 ()

@end

@implementation QX9_GCMineFirstOpCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor whiteColor];
        [self setUI];
        
    }
    return self;
}

- (void)setUI
{
    NSArray *titles = @[@"任务中心",@"美颜",@"我的认证",@"设置"];
    NSArray *images = @[@"mmine_task",@"mmine_beauty",@"mmine_auth",@"mmine_setting"];
    CGFloat topY = 10;
    CGFloat img_topY = 20;
    CGFloat itemH = 40;
    CGFloat titleH = 14;
    CGFloat title_bottomY = 20;
    CGFloat offsetX = 16;
    
    CGFloat containerH = img_topY + itemH + titleH+title_bottomY;
    CGFloat containerW = (Screen_W - offsetX*2);
    
    
    UIView *containerView = UIView.new;
    containerView.backgroundColor = UIColor.whiteColor;
    [self.contentView addSubview:containerView];
    [containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topY);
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
        
        [self configItems:itemsView];
        
        UIImageView *imgView = (UIImageView *)[itemsView viewWithTag:100];
        imgView.image = [GCMineModuleService imageNamed:images[i]];
        
        UILabel *desLabel = (UILabel *)[itemsView viewWithTag:101];
        desLabel.text = titles[i];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(itemsAction:)];
        [itemsView addGestureRecognizer:tap];
    }
}


- (void)configItems:(UIView *)itemsView
{
    CGFloat img_topY = 20;
    CGFloat itemH = 40;
    
    UIImageView *imgView = UIImageView.new;
    imgView.tag = 100;
    [itemsView addSubview:imgView];
    
    UILabel *desLabel = UILabel.new;
    desLabel.tag = 101;
    desLabel.font = GCFont(10);
    desLabel.textColor = [UIColor colorWithHexString:@"#15193B"];
    desLabel.textAlignment = NSTextAlignmentCenter;
    [itemsView addSubview:desLabel];
    
    [imgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(itemsView.mas_top).offset(img_topY);
        make.centerX.equalTo(itemsView.mas_centerX);
        make.width.height.equalTo(@(itemH));
    }];
    
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(imgView.mas_bottom).offset(5);
        make.centerX.equalTo(itemsView.mas_centerX);
        make.height.equalTo(@(12));
    }];
    
    
}

#pragma mark - actions

- (void)itemsAction:(UITapGestureRecognizer *)tap
{
    NSInteger index = tap.view.tag - 9999;
    
    
}

@end
