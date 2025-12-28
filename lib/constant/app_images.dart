import 'dart:ui';
import 'dart:io';

class AppImages {
  static final AppImages instance = AppImages._internal();

  AppImages._internal();

  factory AppImages() {
    return instance;
  }

  // login part items ..................................

  String  logo = 'assets/logo.png';

  String  goldTree ='assets/gold_tree.png';

  String  sendIcon = 'assets/send_icon.svg';

  String  backIcon = 'assets/icon_back.svg';

  String  pwdHideIcon = 'assets/pwd_hide_icon.svg';

  String  menuIcon = 'assets/menu_icon.svg';

  String  bellIcon = 'assets/bell_icon.svg';


  // bottom navigation bar items .......................

  String  homeIcon = 'assets/home_icon.svg';

  String  chitsIcon = 'assets/chits_icon.svg';

  String  autionIcon = 'assets/auction_icon.svg';

  String  historyIcon = 'assets/history_icon.svg';

  String  filledHomeIcon = 'assets/filled_home_icon.svg';

  String  filledChitsIcon = 'assets/filled_chits_icon.svg';

  String  filledAutionIcon ='assets/filled_auction_icon.svg';

  String  filledHistoryIcon = 'assets/filled_history_icon.svg';

  // home part items ............................................

  String homeBanner ='assets/home_banner.png';

  String  starIcon = 'assets/star_icon.png';

  String  dropDownIcon = 'assets/drop_down_icon.svg';

  String  chitFileIcon = 'assets/chit_file.png';

  String  edit = 'assets/edit.svg';

  // Payment page


  String  debitcard = 'assets/debitcard.png';
  String  creditcard = 'assets/creditcard.png';
  String  gpay = 'assets/gpay.png';
  String  paypal = 'assets/paypal.png';
  String  applepay = 'assets/applepay.png';
  String  kotak = 'assets/kotak.png';
  String  sbi = 'assets/sbi.png';
  String  visa = 'assets/visa.png';
}



class GlobalUserData {
  static final GlobalUserData instance = GlobalUserData._internal();

  File? profileImage;

  GlobalUserData._internal();

  factory GlobalUserData() => instance;
}

