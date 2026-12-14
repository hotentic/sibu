module SibuCustomHelper
  def site_signature
    tag.p("Signature du site hôte", id: "host_signature")
  end
end
