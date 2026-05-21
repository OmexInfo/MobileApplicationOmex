import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pcfitment/apihandle/app_exceptions.dart';
import 'package:pcfitment/apihandle/dio_client.dart';
import 'package:pcfitment/component/internet_connection_manager.dart';
import 'package:pcfitment/component/language.dart';
import 'package:pcfitment/component/msg_show.dart';
import 'package:pcfitment/screen/vimeo_player.dart';
import 'package:pcfitment/screen/youtube_player.dart';
import 'package:pcfitment/utils/constants.dart';
import 'package:pcfitment/utils/network.dart';
import 'package:pcfitment/utils/url.dart';
import 'package:pcfitment/widgets/navigation.dart';
import 'package:pcfitment/widgets/snackbar.dart';
import 'package:shimmer/shimmer.dart';

class HelpPage extends StatefulWidget {
  final String toolbarTitle;

  const HelpPage({super.key, required this.toolbarTitle});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  String titleLbl = '';
  String videoPlayLbl = '';
  String internetTitleLbl = '';
  String internetMsgLbl = '';
  String retryBtnLbl = '';

  List<dynamic> videoList = [];
  bool isLoading = false;
  final ScrollController _scrollController = ScrollController();

  InternetConnectionManager internetConnectionManager = InternetConnectionManager();
  bool? internetConnectionCheck;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await dataLableFetch();
    if (mounted) {
      _checkInternetAndFetch();
    }
  }
  Future<void> _checkInternetAndFetch() async {
    final hasInternet = await Network.isConnected();
    if (mounted) {
      setState(() {
        internetConnectionCheck = hasInternet;
      });
      if (internetConnectionCheck != null && internetConnectionCheck!) {
        isLoading = true;
        videoAPICall();
      }
    }
  }
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          titleLbl.isNotEmpty ? titleLbl : widget.toolbarTitle,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: buildUIContent(),
    );
  }

  Widget buildUIContent() {
    if (internetConnectionCheck == null) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          strokeWidth: 3,
        ),
      );
    } else if (!internetConnectionCheck!) {
      return CustomMsgShow(
        imagePath: 'assets/images/ic_no_internet.png',
        buttonText: retryBtnLbl.isNotEmpty ? retryBtnLbl : 'Retry',
        msgText: internetTitleLbl.isNotEmpty ? internetTitleLbl : Constants.networkTitleMsg,
        additionalText: internetMsgLbl.isNotEmpty ? internetMsgLbl : Constants.networkMsg,
        onPressed: () {
          Navigation.pushReplacement(
            context,
            HelpPage(toolbarTitle: titleLbl.isNotEmpty ? titleLbl : widget.toolbarTitle),
          );
        },
      );
    } else {
      return buildAllContent();
    }
  }

  Widget buildAllContent() {
    return ListView.builder(
      padding: EdgeInsets.all(20),
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: _getItemCount(),
      itemBuilder: (context, index) {
        if (videoList.isEmpty && isLoading) {
          return _buildShimmerCard();
        }
        final part = videoList[index];
        return _buildVideoCard(
          videoTitle: part['VideoTitle'] ?? '',
          labelTitle: part['LabelTitle'] ?? '',
          imageUrl: part['VideoImage'] ?? '',
          videoUrl: part['VideoLink'] ?? '',
          index: index,
        );
      },
    );
  }

  int _getItemCount() {
    if (videoList.isEmpty && isLoading) {
      return 10; // Number of shimmer placeholders
    }
    return videoList.length;
  }

  Widget _buildShimmerCard() {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shimmer for thumbnail
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
            ),
            // Shimmer for title and label
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 16,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 12,
                    width: 200,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build video card
  Widget _buildVideoCard({
    required String videoTitle,
    required String labelTitle,
    required String imageUrl,
    required String videoUrl,
    required int index,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _navigateToVideoPlayer(videoUrl),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildThumbnail(imageUrl),
            _buildVideoInfo(videoTitle, labelTitle),
          ],
        ),
      ),
    );
  }

  void _navigateToVideoPlayer(String videoUrl) {
    if (videoUrl.contains('https://www.youtube.com/')) {
      final videoId = _extractYouTubeId(videoUrl);
      if (videoId.isNotEmpty) {
        Navigation.push(
          context,
          YoutubePlayerPage(
            toolbarTitle: videoPlayLbl.isNotEmpty ? videoPlayLbl : 'Video Play',
            id: videoId,
          ),
        );
      } else {
        snackBarErrorMsg(context, 'Invalid YouTube URL');
      }
    } else if (videoUrl.contains('https://player.vimeo.com/')) {
      final vimeoId = _extractVimeoId(videoUrl);
      if (vimeoId.isNotEmpty) {
        Navigation.push(
          context,
          VimeoPlayerPage(
            toolbarTitle: videoPlayLbl.isNotEmpty ? videoPlayLbl : 'Video Play',
            id: vimeoId,
          ),
        );
      } else {
        if (kDebugMode) print('Vimeo Video ID not found.');
        snackBarErrorMsg(context, 'Invalid Vimeo URL');
      }
    } else {
      snackBarErrorMsg(context, 'Video format not supported');
    }
  }

  String _extractYouTubeId(String url) {
    final uri = Uri.parse(url);
    return uri.queryParameters['v'] ?? '';
  }

  String _extractVimeoId(String url) {
    final regex = RegExp(r'/(\d+)\??'); // Matches a sequence of digits after the last slash
    final match = regex.firstMatch(url);
    return match?.group(1) ?? '';
  }

  /// Build video thumbnail with play button overlay
  Widget _buildThumbnail(String imageUrl) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(12),
          ),
          child: Image.network(
            imageUrl,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 200,
                color: Colors.grey[300],
                child: const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;

              return Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  height: 200,
                  color: Colors.white,
                ),
              );
            },
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                size: 40,
                color: Colors.red,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoInfo(String videoTitle, String labelTitle) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            videoTitle,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (labelTitle.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              labelTitle,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> dataLableFetch() async {
    //titleLbl = await LanguageChange().strTranslatedValue('Help?');
    videoPlayLbl = await LanguageChange().strTranslatedValue('Video Play');

    internetTitleLbl = await LanguageChange().strTranslatedValue('Internet Title');
    internetMsgLbl = await LanguageChange().strTranslatedValue('Internet Message');
    retryBtnLbl = await LanguageChange().strTranslatedValue('Retry');

    if (mounted) setState(() {});
  }

  Future<void> videoAPICall() async {
    if (await Network.isConnected()) {
      videoList.clear();
      DioClient().getQueryParam(videoUrl).then((value) {
        if (value['StatusCode'] == 200) {
          if (mounted) {
            setState(() {
              isLoading = false;
              videoList = value['data'];
            });
          }
        } else {
          if (mounted) {
            setState(() {
              isLoading = false;
            });
            snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
          }
        }
      }).catchError((error) {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
          handleError(error);
        }
      });
    } else {
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  void handleError(AppException error) {
    if (error is BadRequestException) {
      var message = error.message;
      snackBarErrorMsg(context, message!);
    } else if (error is TimeOutException) {
      var message = error.message;
      snackBarErrorMsg(context, message!);
    } else if (error is FetchDataException) {
      var message = error.message;
      snackBarErrorMsg(context, message!);
    } else if (error is ApiNotRespondingException) {
      snackBarErrorMsg(context, 'Oops! It took longer to respond.');
    } else if (error is UnAuthorizedException) {
      snackBarErrorMsg(context, 'Unauthorized request.');
    } else if (error is SocketException) {
      var message = error.message;
      snackBarErrorMsg(context, 'Socket error occurred: $message');
    } else {
      // Handle other unexpected errors
      snackBarErrorMsg(context, 'Unexpected error occurred.');
    }
  }
}