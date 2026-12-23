// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers = (Serializers().toBuilder()
      ..add($AlbumSummary.serializer)
      ..add(AddAlbumItemsResponse.serializer)
      ..add(AddTagAssetsResponse.serializer)
      ..add(AdminCreateUserRequest.serializer)
      ..add(AdminUserDeleteRequest.serializer)
      ..add(AdminUserDeleteRequestDisposeEnum.serializer)
      ..add(AdminUserListResponse.serializer)
      ..add(AdminUserPatch.serializer)
      ..add(AdminUserResponse.serializer)
      ..add(AlbumAudienceRequest.serializer)
      ..add(AlbumAudienceResponse.serializer)
      ..add(AlbumAudienceSkip.serializer)
      ..add(AlbumAudienceSkipReasonEnum.serializer)
      ..add(AlbumCreateRequest.serializer)
      ..add(AlbumCreateResponse.serializer)
      ..add(AlbumDetail.serializer)
      ..add(AlbumDetailCallerRoleEnum.serializer)
      ..add(AlbumDetailTypeEnum.serializer)
      ..add(AlbumFacetCount.serializer)
      ..add(AlbumItem.serializer)
      ..add(AlbumItemAsset.serializer)
      ..add(AlbumItemAssetKindEnum.serializer)
      ..add(AlbumItemsRequest.serializer)
      ..add(AlbumOwnerRef.serializer)
      ..add(AlbumPatch.serializer)
      ..add(AlbumPathCompletion.serializer)
      ..add(AlbumPathCompletionsResponse.serializer)
      ..add(AlbumRescanAllResponse.serializer)
      ..add(AlbumRescanResponse.serializer)
      ..add(AlbumShareEntry.serializer)
      ..add(AlbumSummaryCallerRoleEnum.serializer)
      ..add(AlbumSummaryTypeEnum.serializer)
      ..add(AlbumTimelinePreferenceRequest.serializer)
      ..add(AlbumTimelinePreferenceResponse.serializer)
      ..add(AlbumWallResponse.serializer)
      ..add(AssetAlbumRef.serializer)
      ..add(AssetAlbumRefCallerRoleEnum.serializer)
      ..add(AssetAlbumRefTypeEnum.serializer)
      ..add(AssetCoordinates.serializer)
      ..add(AssetDetail.serializer)
      ..add(AssetDetailKindEnum.serializer)
      ..add(AssetDetailTakenAtSourceEnum.serializer)
      ..add(AssetFaceSummary.serializer)
      ..add(AssetNotice.serializer)
      ..add(AssetNoticeCodeEnum.serializer)
      ..add(AssetPatch.serializer)
      ..add(AssetPlaceRef.serializer)
      ..add(AssetResponse.serializer)
      ..add(AssetResponseKindEnum.serializer)
      ..add(AssetResponseStateEnum.serializer)
      ..add(AssetTagSummary.serializer)
      ..add(BatchRequest.serializer)
      ..add(BatchRequestActionEnum.serializer)
      ..add(BatchResponse.serializer)
      ..add(BearerSession.serializer)
      ..add(CameraFacetCount.serializer)
      ..add(ClusterDetail.serializer)
      ..add(ClusterFaceResponse.serializer)
      ..add(ConcurrencyPreset.serializer)
      ..add(CreateAdminRequest.serializer)
      ..add(DeleteModel200Response.serializer)
      ..add(DerivativeFormat.serializer)
      ..add(DerivativesSummaryResponse.serializer)
      ..add(DeviceSession.serializer)
      ..add(DeviceSessionKindEnum.serializer)
      ..add(DownloadFormat.serializer)
      ..add(Error.serializer)
      ..add(ErrorCodeEnum.serializer)
      ..add(ExifSummary.serializer)
      ..add(FaceBbox.serializer)
      ..add(FaceBoxPatchRequest.serializer)
      ..add(FaceBoxPatchResponse.serializer)
      ..add(FaceCreateRequest.serializer)
      ..add(FaceCreated.serializer)
      ..add(FaceDetail.serializer)
      ..add(FaceDetailAsset.serializer)
      ..add(ImageSettingsResponse.serializer)
      ..add(ImageSettingsResponsePreviewSizeEnum.serializer)
      ..add(ImageSettingsResponseTileSizeEnum.serializer)
      ..add(ImageSettingsUpdateRequest.serializer)
      ..add(ImageSettingsUpdateRequestPreviewSizeEnum.serializer)
      ..add(ImageSettingsUpdateRequestTileSizeEnum.serializer)
      ..add(JobRunKind.serializer)
      ..add(JobRunListResponse.serializer)
      ..add(JobRunResponse.serializer)
      ..add(JobRunState.serializer)
      ..add(JobRunSummary.serializer)
      ..add(JobsSummaryResponse.serializer)
      ..add(KindFacetCount.serializer)
      ..add(LabelPersonRequest.serializer)
      ..add(LanDiscoverySettings.serializer)
      ..add(LatestJobRuns.serializer)
      ..add(LoginRequest.serializer)
      ..add(MapConfigResponse.serializer)
      ..add(MediaKind.serializer)
      ..add(MemoryCreateRequest.serializer)
      ..add(MemoryCreateResponse.serializer)
      ..add(MergePeopleRequest.serializer)
      ..add(MergePeopleResponse.serializer)
      ..add(ModelActivateResponse.serializer)
      ..add(ModelCatalogEntry.serializer)
      ..add(ModelDimensionChange.serializer)
      ..add(ModelDownloadResponse.serializer)
      ..add(ModelListResponse.serializer)
      ..add(ModelParams.serializer)
      ..add(ModelProbeAcceptedResponse.serializer)
      ..add(ModelProbeResponse.serializer)
      ..add(ModelProbeResponseInputSize.serializer)
      ..add(ModelProbeResponseProgress.serializer)
      ..add(ModelProbeResponseStateEnum.serializer)
      ..add(ModelRef.serializer)
      ..add(ModelRerunResponse.serializer)
      ..add(ModelResponse.serializer)
      ..add(ModelResponseInputSize.serializer)
      ..add(ModelScanResponse.serializer)
      ..add(ModelSettingsResponse.serializer)
      ..add(ModelSettingsUpdateRequest.serializer)
      ..add(ModelSlot.serializer)
      ..add(ModelSource.serializer)
      ..add(ModelSourceSwitchRequest.serializer)
      ..add(ModelSourceSwitchRequestKindEnum.serializer)
      ..add(ModelSourceSwitchResponse.serializer)
      ..add(ModelSourceSwitchResponseDimensionChanged.serializer)
      ..add(MoveFaceRequest.serializer)
      ..add(MoveFaceResponse.serializer)
      ..add(PairingConsumeRequest.serializer)
      ..add(PairingTokenResponse.serializer)
      ..add(PasswordChangeRequest.serializer)
      ..add(PausedJobsState.serializer)
      ..add(PersonAvatarResponse.serializer)
      ..add(PersonBirthdateResponse.serializer)
      ..add(PersonFacetCount.serializer)
      ..add(PersonLabel.serializer)
      ..add(PersonLabelResponse.serializer)
      ..add(PersonSummary.serializer)
      ..add(PipelineCounts.serializer)
      ..add(PipelineJobCounts.serializer)
      ..add(PlaceFacetCount.serializer)
      ..add(PlaceSummary.serializer)
      ..add(PlacesDatabaseResponse.serializer)
      ..add(PlacesRerunRequest.serializer)
      ..add(PlacesRerunRequestModeEnum.serializer)
      ..add(PlacesRerunResponse.serializer)
      ..add(RebuildDerivativesRequest.serializer)
      ..add(RebuildDerivativesRequestScopeEnum.serializer)
      ..add(RebuildDerivativesResponse.serializer)
      ..add(RemoveAlbumItemsResponse.serializer)
      ..add(RemoveTagAssetsResponse.serializer)
      ..add(RunBudgetSettingsResponse.serializer)
      ..add(RunBudgetSettingsUpdateRequest.serializer)
      ..add(SearchFacets.serializer)
      ..add(SearchResponse.serializer)
      ..add(ServerInfo.serializer)
      ..add(SessionInfo.serializer)
      ..add(SessionInfoKindEnum.serializer)
      ..add(SetPersonAvatarRequest.serializer)
      ..add(SetPersonBirthdateRequest.serializer)
      ..add(SlotState.serializer)
      ..add(SlotStateResponse.serializer)
      ..add(SlotStateResponseProgress.serializer)
      ..add(SlotStateResponseSource.serializer)
      ..add(SlotStateResponseSourceKindEnum.serializer)
      ..add(StorageSettingsResponse.serializer)
      ..add(StorageSettingsUpdateRequest.serializer)
      ..add(TagAssetsRequest.serializer)
      ..add(TagFacetCount.serializer)
      ..add(TagNameRequest.serializer)
      ..add(TagSummary.serializer)
      ..add(TilesSettingsResponse.serializer)
      ..add(TilesSettingsUpdateRequest.serializer)
      ..add(TimelineItem.serializer)
      ..add(TimelineItemKindEnum.serializer)
      ..add(TimelineItemTakenAtSourceEnum.serializer)
      ..add(TimelineResponse.serializer)
      ..add(TranscodePreset.serializer)
      ..add(TranscodingSettingsResponse.serializer)
      ..add(TranscodingSettingsResponseConcurrencyEnum.serializer)
      ..add(TranscodingSettingsUpdateRequest.serializer)
      ..add(TranscodingSettingsUpdateRequestConcurrencyEnum.serializer)
      ..add(TrashBatchRequest.serializer)
      ..add(TrashBatchRequestActionEnum.serializer)
      ..add(TrashBatchResponse.serializer)
      ..add(TrashItem.serializer)
      ..add(TrashItemKindEnum.serializer)
      ..add(TrashItemStorageKindEnum.serializer)
      ..add(TrashItemTakenAtSourceEnum.serializer)
      ..add(TrashResponse.serializer)
      ..add(TrashSettingsResponse.serializer)
      ..add(TrashSettingsUpdateRequest.serializer)
      ..add(TrashSweepResponse.serializer)
      ..add(UnnamedClusterSummary.serializer)
      ..add(UnnamedClustersResponse.serializer)
      ..add(UpdateCheckResponse.serializer)
      ..add(UpdateCheckSettingsResponse.serializer)
      ..add(UpdateCheckSettingsUpdateRequest.serializer)
      ..add(UpdateCheckStatus.serializer)
      ..add(User.serializer)
      ..add(UserListResponse.serializer)
      ..add(UserLocale.serializer)
      ..add(UserRole.serializer)
      ..add(UserSelfPatch.serializer)
      ..add(UserSelfResponse.serializer)
      ..add(UserSummary.serializer)
      ..add(UserTheme.serializer)
      ..add(ValidationIssue.serializer)
      ..add(ValidationIssueCodeEnum.serializer)
      ..add(ValidationIssueFormatEnum.serializer)
      ..add(ValidationIssueUnitEnum.serializer)
      ..add(VerifyOriginalsResponse.serializer)
      ..add(YearFacetCount.serializer)
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AdminUserResponse)]),
          () => ListBuilder<AdminUserResponse>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AlbumAudienceSkip)]),
          () => ListBuilder<AlbumAudienceSkip>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AlbumAudienceSkip)]),
          () => ListBuilder<AlbumAudienceSkip>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(AlbumPathCompletion)]),
          () => ListBuilder<AlbumPathCompletion>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AlbumShareEntry)]),
          () => ListBuilder<AlbumShareEntry>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AlbumAudienceSkip)]),
          () => ListBuilder<AlbumAudienceSkip>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AlbumSummary)]),
          () => ListBuilder<AlbumSummary>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AssetFaceSummary)]),
          () => ListBuilder<AssetFaceSummary>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AssetTagSummary)]),
          () => ListBuilder<AssetTagSummary>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AssetAlbumRef)]),
          () => ListBuilder<AssetAlbumRef>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AssetNotice)]),
          () => ListBuilder<AssetNotice>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(FaceDetail)]),
          () => ListBuilder<FaceDetail>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(JobRunResponse)]),
          () => ListBuilder<JobRunResponse>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ModelResponse)]),
          () => ListBuilder<ModelResponse>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ModelResponse)]),
          () => ListBuilder<ModelResponse>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(SlotStateResponse)]),
          () => ListBuilder<SlotStateResponse>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ModelCatalogEntry)]),
          () => ListBuilder<ModelCatalogEntry>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(PersonFacetCount)]),
          () => ListBuilder<PersonFacetCount>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(PlaceFacetCount)]),
          () => ListBuilder<PlaceFacetCount>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(YearFacetCount)]),
          () => ListBuilder<YearFacetCount>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CameraFacetCount)]),
          () => ListBuilder<CameraFacetCount>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(KindFacetCount)]),
          () => ListBuilder<KindFacetCount>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AlbumFacetCount)]),
          () => ListBuilder<AlbumFacetCount>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TagFacetCount)]),
          () => ListBuilder<TagFacetCount>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AlbumItem)]),
          () => ListBuilder<AlbumItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AlbumShareEntry)]),
          () => ListBuilder<AlbumShareEntry>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TimelineItem)]),
          () => ListBuilder<TimelineItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TimelineItem)]),
          () => ListBuilder<TimelineItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TrashItem)]),
          () => ListBuilder<TrashItem>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(UnnamedClusterSummary)]),
          () => ListBuilder<UnnamedClusterSummary>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(UserSummary)]),
          () => ListBuilder<UserSummary>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(bool)]),
          () => MapBuilder<String, bool>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>()))
    .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
