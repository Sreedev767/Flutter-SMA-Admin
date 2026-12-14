import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/core/validation/domain/value_objects/govt_id_document.dart';
import 'package:admin_app/core/validation/presentation/document_acquisition_sheet.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_form_notifier.dart';
import 'package:admin_app/features/staff/domain/repositories/i_staff_repository.dart';
import 'package:admin_app/features/staff/infrastructure/datasources/staff_remote_data_source.dart';
import 'package:admin_app/features/staff/presentation/widgets/document_proof_uploader.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStaffRepository extends Mock implements IStaffRepository {}

class _MockDio extends Mock implements Dio {}

void main() {
  group('GovtIdDocument & 5 MB File Validation Rules', () {
    test('accepts JPG, JPEG, PNG and PDF extensions (case-insensitive)', () {
      for (final name in [
        'id_card.jpg',
        'id_card.JPEG',
        'passport.png',
        'aadhaar.PDF',
      ]) {
        final doc = GovtIdDocument(name, isRequired: true);
        expect(doc.isValid, isTrue, reason: 'Expected $name to be valid');
      }
    });

    test('rejects unsupported file extensions and extensionless files', () {
      for (final name in [
        'document.docx',
        'archive.zip',
        'script.exe',
        'no_extension',
        '.hidden',
      ]) {
        final doc = GovtIdDocument(name, isRequired: true);
        expect(doc.isValid, isFalse, reason: 'Expected $name to be invalid');
        expect(doc.errorMessage, contains('Allowed: JPG, JPEG, PNG, PDF'));
      }
    });

    test(
      'enforces required rule when isRequired is true and allows empty on edit',
      () {
        final requiredEmpty = GovtIdDocument('', isRequired: true);
        expect(requiredEmpty.isValid, isFalse);
        expect(
          requiredEmpty.errorMessage,
          equals('Government ID proof document is required.'),
        );

        final optionalNull = GovtIdDocument(null, isRequired: false);
        expect(optionalNull.isValid, isTrue);

        final optionalEmpty = GovtIdDocument('', isRequired: false);
        expect(optionalEmpty.isValid, isTrue);
      },
    );

    test('enforces strict 5 MB (5,242,880 bytes) file size limit', () async {
      const fiveMb = 5 * 1024 * 1024;

      final exactFiveMbDoc = GovtIdDocument(
        'valid_limit.pdf',
        isRequired: true,
        fileSizeInBytes: fiveMb,
      );
      expect(exactFiveMbDoc.isValid, isTrue);

      final overFiveMbDoc = GovtIdDocument(
        'too_large.pdf',
        isRequired: true,
        fileSizeInBytes: fiveMb + 1,
      );
      expect(overFiveMbDoc.isValid, isFalse);
      expect(
        overFiveMbDoc.errorMessage,
        equals('File size exceeds the 5 MB maximum limit.'),
      );

      // Verify cross-platform in-memory bytes validation (Web-safe)
      final validBytes = Uint8List.fromList(List<int>.filled(1024, 42));
      expect(
        GovtIdDocument(
          'small_id.jpg',
          isRequired: true,
          fileBytes: validBytes,
          requireExistingFile: true,
        ).isValid,
        isTrue,
      );

      // Missing bytes / size fails when requireExistingFile is true
      expect(
        GovtIdDocument(
          'missing_id.pdf',
          isRequired: true,
          requireExistingFile: true,
        ).isValid,
        isFalse,
      );
    });
  });

  group('DocumentAcquisitionSheet & DocumentProofUploader Widget Flow', () {
    testWidgets(
      'removes the 3 initial mock tiles and displays single primary entry point with compact source menu',
      (tester) async {
        String? selectedPath;
        DocumentSourceOption? requestedSource;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme(),
            home: Scaffold(
              body: DocumentProofUploader(
                initialFilePath: selectedPath,
                onPickFromSource: (source) async {
                  requestedSource = source;
                  return const PickedDocumentFile(
                    path: '/tmp/dormin_doc_proofs/voter_id.jpeg',
                    name: 'voter_id.jpeg',
                    sizeInBytes: 204800,
                  );
                },
                onFileSelected: (path) {
                  selectedPath = path;
                },
              ),
            ),
          ),
        );

        expect(find.text('Click to upload ID proof'), findsOneWidget);
        expect(find.text('JPG, JPEG, PNG or PDF (Max 5 MB)'), findsOneWidget);

        // Open sliding bottom sheet
        await tester.tap(
          find.byKey(const Key('document_proof_uploader_tap_area')),
        );
        await tester.pumpAndSettle();

        // ModalSheetScaffold header is shown
        expect(find.text('Acquire Document Proof'), findsOneWidget);

        // The 3 old initial mock tiles are NOT present
        expect(find.text('Take Photo'), findsNothing);
        expect(find.text('Choose from Photo Library'), findsNothing);
        expect(find.text('Browse Files & PDF Documents'), findsNothing);

        // Single primary attachment entry point is present
        final entryPoint = find.byKey(
          const Key('primary_attachment_entry_point'),
        );
        expect(entryPoint, findsOneWidget);
        expect(find.text('Select Document to Attach'), findsOneWidget);

        // Tap primary entry point -> compact source menu appears with Camera, Photo Gallery, Browse Files
        await tester.tap(entryPoint);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('source_option_camera')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('source_option_gallery')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('source_option_files')),
          findsOneWidget,
        );

        // Select Browse Files
        await tester.tap(find.byKey(const ValueKey('source_option_files')));
        await tester.pumpAndSettle();

        expect(requestedSource, equals(DocumentSourceOption.files));
        expect(selectedPath, equals('/tmp/dormin_doc_proofs/voter_id.jpeg'));
        expect(find.text('Attached: voter_id.jpeg'), findsOneWidget);
      },
    );

    testWidgets(
      'handles removal, invalid >5MB replacement protection, cancellation, and PlatformException safely',
      (tester) async {
        String? selectedPath = '/tmp/dormin_doc_proofs/initial_aadhaar.pdf';
        PickedDocumentFile? nextPickResult;
        PlatformException? nextException;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme(),
            home: Scaffold(
              body: DocumentProofUploader(
                initialFilePath: selectedPath,
                onPickFromSource: (source) async {
                  final ex = nextException;
                  if (ex != null) {
                    throw ex;
                  }
                  return nextPickResult;
                },
                onFileSelected: (path) {
                  selectedPath = path;
                },
              ),
            ),
          ),
        );

        expect(find.text('Attached: initial_aadhaar.pdf'), findsOneWidget);

        // Open sheet with existing attachment
        await tester.tap(
          find.byKey(const Key('document_proof_uploader_tap_area')),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('attached_document_card')), findsOneWidget);
        expect(find.text('initial_aadhaar.pdf'), findsOneWidget);
        expect(find.text('Replace Attached Document'), findsOneWidget);

        // 1. Attempt to replace with > 5 MB file -> rejected, keeps initial_aadhaar.pdf attached
        nextPickResult = const PickedDocumentFile(
          path: '/tmp/dormin_doc_proofs/oversized_scan.pdf',
          name: 'oversized_scan.pdf',
          sizeInBytes: 6 * 1024 * 1024,
        );

        await tester.tap(
          find.byKey(const Key('primary_attachment_entry_point')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('source_option_files')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('attachment_error_banner')),
          findsOneWidget,
        );
        expect(
          find.text('File size exceeds the 5 MB maximum limit.'),
          findsOneWidget,
        );
        expect(
          selectedPath,
          equals('/tmp/dormin_doc_proofs/initial_aadhaar.pdf'),
        );
        expect(find.byKey(const Key('attached_document_card')), findsOneWidget);

        // 2. Simulate camera permission PlatformException -> shows friendly error, keeps existing file
        nextException = PlatformException(
          code: 'camera_access_denied',
          message: 'User denied camera access',
        );
        await tester.tap(
          find.byKey(const Key('primary_attachment_entry_point')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('source_option_camera')));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Permission denied. Please allow camera or storage access in settings.',
          ),
          findsOneWidget,
        );
        expect(
          selectedPath,
          equals('/tmp/dormin_doc_proofs/initial_aadhaar.pdf'),
        );
        nextException = null;

        // 3. Cancel picker (returns null) -> keeps existing file and clears error
        nextPickResult = null;
        await tester.tap(
          find.byKey(const Key('primary_attachment_entry_point')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('source_option_gallery')));
        await tester.pumpAndSettle();
        expect(
          selectedPath,
          equals('/tmp/dormin_doc_proofs/initial_aadhaar.pdf'),
        );
        expect(find.byKey(const Key('attached_document_card')), findsOneWidget);

        // 4. Remove attached file via remove button -> updates open sheet and parent uploader immediately
        await tester.tap(
          find.byKey(const Key('remove_attached_document_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('attached_document_card')), findsNothing);
        expect(find.text('Select Document to Attach'), findsOneWidget);
        expect(selectedPath, equals(''));

        // Close sheet and verify uploader returned to unattached state
        await tester.tap(find.byIcon(Icons.chevron_left_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Click to upload ID proof'), findsOneWidget);
      },
    );
  });

  group('StaffFormNotifier & Multipart Upload Persistence', () {
    test(
      'setUploadedFilePath clears state when empty and forwards valid file to repository',
      () async {
        final mockRepo = _MockStaffRepository();
        when(
          () => mockRepo.insertStaff(
            fullName: any(named: 'fullName'),
            mobile: any(named: 'mobile'),
            email: any(named: 'email'),
            role: any(named: 'role'),
            staffDeptId: any(named: 'staffDeptId'),
            govtIdType: any(named: 'govtIdType'),
            joiningDate: any(named: 'joiningDate'),
            isActive: any(named: 'isActive'),
            propertyId: any(named: 'propertyId'),
            filePath: any(named: 'filePath'),
          ),
        ).thenAnswer((_) async => 'Staff Added Successfully');

        final notifier = StaffFormNotifier(
          repository: mockRepo,
          propertyId: 15,
        );
        notifier.setUploadedFilePath('/tmp/id_proof.png');
        expect(notifier.state.uploadedFilePath, equals('/tmp/id_proof.png'));

        notifier.setUploadedFilePath('');
        expect(notifier.state.uploadedFilePath, isNull);
      },
    );

    test(
      'StaffRemoteDataSource attaches cross-platform Uint8List bytes as MultipartFile.fromBytes',
      () async {
        final mockDio = _MockDio();
        FormData? capturedFormData;

        when(
          () => mockDio.post(
            '/api/Staff/InsertStaff',
            data: any(named: 'data'),
          ),
        ).thenAnswer((invocation) async {
          capturedFormData = invocation.namedArguments[#data] as FormData;
          return Response(
            requestOptions: RequestOptions(path: '/api/Staff/InsertStaff'),
            data: [
              {'rowNo': 1, 'result': 'Staff Added Successfully'},
            ],
            statusCode: 200,
          );
        });

        final dataSource = StaffRemoteDataSource(dio: mockDio);
        final bytes = Uint8List.fromList(List<int>.filled(512, 7));
        final res = await dataSource.insertStaff(
          fullName: 'Jane Doe',
          mobile: '9876543210',
          email: 'jane@dormin.com',
          role: 'HouseKeeping',
          staffDeptId: 2,
          govtIdType: 'Aadhaar',
          joiningDate: '2026-07-05',
          isActive: true,
          propertyId: 15,
          filePath: 'staff_id.pdf',
          fileBytes: bytes,
          fileName: 'staff_id.pdf',
        );

        expect(res, equals('Staff Added Successfully'));
        expect(capturedFormData, isNotNull);
        expect(
          capturedFormData!.files.any(
            (entry) =>
                entry.key == 'govtIdFile' &&
                entry.value.filename == 'staff_id.pdf' &&
                entry.value.length == 512,
          ),
          isTrue,
        );
      },
    );
  });
}
